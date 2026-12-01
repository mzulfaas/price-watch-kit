import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'price_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => PriceWatchProvider(),
      child: const PriceWatchApp(),
    ),
  );
}

class PriceWatchApp extends StatelessWidget {
  const PriceWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PriceWatch Kit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0984E3), brightness: Brightness.dark),
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        cardTheme: CardThemeData(
          color: const Color(0xFF161B22),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
        ),
      ),
      home: const WatchlistScreen(),
    );
  }
}

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PriceWatchProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('PriceWatch Cross-Retailer', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              backgroundColor: const Color(0xFF00B894).withOpacity(0.2),
              label: Text('${provider.activeAlertsCount} Alerts Hit', style: const TextStyle(color: Color(0xFF00B894), fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.watchlist.length,
        itemBuilder: (context, index) {
          final item = provider.watchlist[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 4),
                        Text('Best: ${item.bestRetailer} • Target: \$${item.targetPrice.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('\$${item.currentPrice.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: item.isAlertTriggered ? const Color(0xFF00B894) : Colors.white)),
                      Text(
                        item.isAlertTriggered ? 'ALERT HIT (-${item.savingsPct}%)' : 'WATCHING',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: item.isAlertTriggered ? const Color(0xFF00B894) : Colors.white54),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
