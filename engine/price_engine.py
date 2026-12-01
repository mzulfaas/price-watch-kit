"""
Zero-dependency Multi-Retailer Price Normalization, Deduplicated Polling,
and Target-Price Alert Engine.
"""
from dataclasses import dataclass, field
import hashlib
import re
from typing import Dict, List, Optional


@dataclass
class RetailerListing:
    retailer: str
    url: str
    raw_title: str
    price: float
    gtin: Optional[str] = None
    mpn: Optional[str] = None


@dataclass
class WatchRule:
    user_id: str
    canonical_id: str
    target_price: Optional[float] = None
    min_discount_pct: Optional[float] = None


def normalize_canonical_id(listing: RetailerListing) -> str:
    """
    3-tier waterfall matching:
    1) Exact GTIN/UPC/EAN
    2) Exact MPN
    3) Normalized alphanumeric title signature
    """
    if listing.gtin and listing.gtin.strip():
        return f"GTIN:{listing.gtin.strip().upper()}"
    if listing.mpn and listing.mpn.strip():
        return f"MPN:{listing.mpn.strip().upper()}"
    tokens = re.findall(r"[a-z0-9]+", listing.raw_title.lower())
    # Drop common filler words so differing retailer titles converge
    stop = {"new", "sealed", "with", "free", "shipping", "the", "for", "edition"}
    core = "-".join(t for t in tokens if t not in stop)[:48]
    return f"TITLE:{core}"


class CostOptimizedPoller:
    """Centralized polling queue with ETag/payload hash delta-caching."""

    def __init__(self) -> None:
        self.payload_hashes: Dict[str, str] = {}
        self.latest_prices: Dict[str, float] = {}
        self.baseline_prices: Dict[str, float] = {}
        self.upstream_calls: int = 0
        self.cache_hits: int = 0

    def poll_canonical(self, canonical_id: str, listings: List[RetailerListing]) -> Dict[str, object]:
        if not listings:
            return {"changed": False, "best_price": None}

        best = min(listings, key=lambda l: l.price)
        fingerprint = hashlib.sha256(
            "|".join(f"{l.retailer}:{l.price:.2f}" for l in sorted(listings, key=lambda x: x.retailer)).encode()
        ).hexdigest()[:16]

        if self.payload_hashes.get(canonical_id) == fingerprint:
            self.cache_hits += 1
            return {"changed": False, "best_price": self.latest_prices[canonical_id]}

        self.upstream_calls += 1
        self.payload_hashes[canonical_id] = fingerprint
        if canonical_id not in self.baseline_prices:
            self.baseline_prices[canonical_id] = best.price
        self.latest_prices[canonical_id] = best.price
        return {"changed": True, "best_price": best.price, "best_retailer": best.retailer}

    def evaluate_alerts(self, rules: List[WatchRule]) -> List[Dict[str, object]]:
        triggered: List[Dict[str, object]] = []
        for rule in rules:
            current = self.latest_prices.get(rule.canonical_id)
            baseline = self.baseline_prices.get(rule.canonical_id)
            if current is None:
                continue
            if rule.target_price is not None and current <= rule.target_price:
                triggered.append({"user_id": rule.user_id, "canonical_id": rule.canonical_id, "reason": "TARGET_PRICE", "price": current})
            elif rule.min_discount_pct is not None and baseline and baseline > 0:
                drop_pct = ((baseline - current) / baseline) * 100.0
                if drop_pct >= rule.min_discount_pct:
                    triggered.append({"user_id": rule.user_id, "canonical_id": rule.canonical_id, "reason": "DISCOUNT_PCT", "drop_pct": round(drop_pct, 1), "price": current})
        return triggered
