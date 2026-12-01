import 'package:flutter/foundation.dart';

class TrackedProduct {
  final String canonicalId;
  final String title;
  final String bestRetailer;
  double currentPrice;
  final double targetPrice;
  final double baselinePrice;

  TrackedProduct({
    required this.canonicalId,
    required this.title,
    required this.bestRetailer,
    required this.currentPrice,
    required this.targetPrice,
    required this.baselinePrice,
  });

  bool get isAlertTriggered => currentPrice <= targetPrice;
  double get savingsPct =>
      baselinePrice > 0 ? double.parse((((baselinePrice - currentPrice) / baselinePrice) * 100).toStringAsFixed(1)) : 0.0;
}

class PriceWatchProvider extends ChangeNotifier {
  final List<TrackedProduct> _watchlist = [
    TrackedProduct(
      canonicalId: 'GTIN:0123456789012',
      title: 'ProGasket 75 Wireless Keyboard',
      bestRetailer: 'BestBuy',
      currentPrice: 129.00,
      targetPrice: 135.00,
      baselinePrice: 159.00,
    ),
    TrackedProduct(
      canonicalId: 'MPN:AV-2TB-NVME',
      title: 'ArmorVault 2TB Portable SSD',
      bestRetailer: 'Amazon',
      currentPrice: 165.00,
      targetPrice: 140.00,
      baselinePrice: 179.00,
    ),
  ];

  List<TrackedProduct> get watchlist => List.unmodifiable(_watchlist);
  int get activeAlertsCount => _watchlist.where((p) => p.isAlertTriggered).length;

  void addWatchItem({
    required String title,
    required String retailer,
    required double currentPrice,
    required double targetPrice,
  }) {
    _watchlist.insert(
      0,
      TrackedProduct(
        canonicalId: 'TITLE:${title.toLowerCase().replaceAll(' ', '-')}',
        title: title,
        bestRetailer: retailer,
        currentPrice: currentPrice,
        targetPrice: targetPrice,
        baselinePrice: currentPrice,
      ),
    );
    notifyListeners();
  }

  void simulatePriceDrop(String canonicalId, double newPrice) {
    final idx = _watchlist.indexWhere((p) => p.canonicalId == canonicalId);
    if (idx != -1) {
      _watchlist[idx].currentPrice = newPrice;
      notifyListeners();
    }
  }
}
