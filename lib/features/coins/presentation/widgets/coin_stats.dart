import 'package:flutter/material.dart';
import '../../../../models/coin_detail.dart';
import '../../../../utils/formatters.dart';
import '../../../../core/app_theme.dart';

class CoinStats extends StatelessWidget {
  final CoinDetail coin;

  const CoinStats({super.key, required this.coin});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Market Stats',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildStatRow(
                    context,
                    'Market Cap',
                    Formatters.formatCurrency(coin.marketCap),
                    Icons.bar_chart,
                  ),
                  const Divider(height: 24),
                  _buildStatRow(
                    context,
                    'Market Cap Rank',
                    '#${coin.marketCapRank}',
                    Icons.trending_up,
                  ),
                  const Divider(height: 24),
                  _buildStatRow(
                    context,
                    '24h Volume',
                    Formatters.formatCurrency(coin.totalVolume),
                    Icons.swap_horiz,
                  ),
                  if (coin.high24h != null && coin.low24h != null)...[
                    const Divider(height: 24),
                    _buildStatRow(
                      context,
                      '24h High',
                      Formatters.formatPrice(coin.high24h!),
                      Icons.arrow_upward,
                      valueColor: AppTheme.successColor,
                    ),
                    const Divider(height: 24),
                    _buildStatRow(
                      context,
                      '24h Low',
                      Formatters.formatPrice(coin.low24h!),
                      Icons.arrow_downward,
                      valueColor: AppTheme.errorColor,
                    ),
                  ],
                  if (coin.circulatingSupply != null)...[
                    const Divider(height: 24),
                    _buildStatRow(
                      context,
                      'Circulating Supply',
                      Formatters.formatNumber(coin.circulatingSupply!),
                      Icons.donut_small,
                    ),
                  ],
                  if (coin.totalSupply != null)...[
                    const Divider(height: 24),
                    _buildStatRow(
                      context,
                      'Total Supply',
                      Formatters.formatNumber(coin.totalSupply!),
                      Icons.account_balance_wallet,
                    ),
                  ],
                  if (coin.maxSupply != null)...[
                    const Divider(height: 24),
                    _buildStatRow(
                      context,
                      'Max Supply',
                      Formatters.formatNumber(coin.maxSupply!),
                      Icons.all_inclusive,
                    ),
                  ],
                  if (coin.ath != null)...[
                    const Divider(height: 24),
                    _buildStatRow(
                      context,
                      'All-Time High',
                      Formatters.formatPrice(coin.ath!),
                      Icons.star,
                      valueColor: AppTheme.warningColor,
                    ),
                  ],
                  if (coin.atl != null)...[
                    const Divider(height: 24),
                    _buildStatRow(
                      context,
                      'All-Time Low',
                      Formatters.formatPrice(coin.atl!),
                      Icons.star_border,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 20,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: valueColor ?? AppTheme.textPrimaryColor,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}