import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/market_data_provider.dart';

class MarketDataScreen extends StatefulWidget {
  const MarketDataScreen({super.key});

  @override
  State<MarketDataScreen> createState() => _MarketDataScreenState();
}

class _MarketDataScreenState extends State<MarketDataScreen> {
  final NumberFormat _priceFormatter =
      NumberFormat.currency(symbol: '\$');
  final NumberFormat _percentFormatter =
      NumberFormat('+#0.##%;-#0.##%');

  @override
  void initState() {
    super.initState();
    Provider.of<MarketDataProvider>(context, listen: false)
        .loadMarketData();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MarketDataProvider>(
      builder: (context, provider, _) {
        Widget content;

        if (provider.isLoading) {
          content = const Center(
            child: CircularProgressIndicator(),
          );
        }

        else if (provider.error != null && provider.error!.isNotEmpty) {
          content = Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.red,
                ),
                const SizedBox(height: 8),
                Text(
                  provider.error!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: provider.loadMarketData,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        else if (provider.marketData.isEmpty) {
          content = const Center(
            child: Text('No market data available'),
          );
        }

        else {
          content = RefreshIndicator(
            onRefresh: provider.loadMarketData,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: provider.marketData.length,
              itemBuilder: (context, index) {
                final item = provider.marketData[index];
                final bool isPositive = item.change24h >= 0;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    onTap: () {
                      // TODO: Navigate to detail screen
                    },
                    title: Text(
                      item.symbol,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      _priceFormatter.format(item.price),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _percentFormatter
                              .format(item.change24h / 100),
                          style: TextStyle(
                            color:
                                isPositive ? Colors.green : Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Vol: ${_priceFormatter.format(item.volume)}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: content,
        );
      },
    );
  }
}
