import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:price_watch_app/main.dart';
import 'package:price_watch_app/price_provider.dart';

void main() {
  test('PriceWatchProvider triggers alert when price drops below target', () {
    final provider = PriceWatchProvider();
    expect(provider.activeAlertsCount, 1);

    provider.simulatePriceDrop('MPN:AV-2TB-NVME', 135.00);
    expect(provider.activeAlertsCount, 2);
  });

  testWidgets('WatchlistScreen displays products and active alert badge', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => PriceWatchProvider(),
        child: const PriceWatchApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PriceWatch Cross-Retailer'), findsOneWidget);
    expect(find.text('1 Alerts Hit'), findsOneWidget);
    expect(find.text('ProGasket 75 Wireless Keyboard'), findsOneWidget);
  });
}
