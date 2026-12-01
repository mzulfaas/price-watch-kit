import unittest
from price_engine import CostOptimizedPoller, RetailerListing, WatchRule, normalize_canonical_id


class PriceEngineTests(unittest.TestCase):
    def test_cross_retailer_matching_converges_on_gtin_and_title(self):
        a = RetailerListing("Amazon", "https://a.co/1", "ProGasket 75 Keyboard", 149.00, gtin="0123456789012")
        b = RetailerListing("BestBuy", "https://bb.com/1", "New Sealed ProGasket 75 Wireless Keyboard", 139.00, gtin="0123456789012")
        self.assertEqual(normalize_canonical_id(a), normalize_canonical_id(b))

        c = RetailerListing("Target", "https://t.com/1", "AirSlim 75 Mechanical", 119.00)
        d = RetailerListing("Walmart", "https://w.com/1", "New AirSlim 75 Mechanical Free Shipping", 115.00)
        self.assertEqual(normalize_canonical_id(c), normalize_canonical_id(d))

    def test_delta_caching_and_alert_triggers(self):
        poller = CostOptimizedPoller()
        cid = "GTIN:0123456789012"
        wave1 = [RetailerListing("Amazon", "u1", "Item", 200.00), RetailerListing("Walmart", "u2", "Item", 195.00)]

        r1 = poller.poll_canonical(cid, wave1)
        self.assertTrue(r1["changed"])
        self.assertEqual(r1["best_price"], 195.00)

        # Identical second poll should hit cache without incrementing upstream_calls
        r2 = poller.poll_canonical(cid, wave1)
        self.assertFalse(r2["changed"])
        self.assertEqual(poller.upstream_calls, 1)
        self.assertEqual(poller.cache_hits, 1)

        # Price drops to 150 -> triggers both target price and 20% discount rules
        wave2 = [RetailerListing("Amazon", "u1", "Item", 150.00), RetailerListing("Walmart", "u2", "Item", 180.00)]
        poller.poll_canonical(cid, wave2)
        alerts = poller.evaluate_alerts([
            WatchRule("user_1", cid, target_price=160.00),
            WatchRule("user_2", cid, min_discount_pct=20.0),
        ])
        self.assertEqual(len(alerts), 2)
        self.assertEqual(alerts[0]["reason"], "TARGET_PRICE")
        self.assertEqual(alerts[1]["reason"], "DISCOUNT_PCT")


if __name__ == "__main__":
    unittest.main()
