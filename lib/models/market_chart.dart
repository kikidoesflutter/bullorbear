class MarketChart {
  final List<PricePoint> prices;

  MarketChart({required this.prices});

  factory MarketChart.fromJson(Map<String, dynamic> json) {
    final pricesData = json['prices'] as List<dynamic>? ?? [];
    
    final prices = pricesData.map((item) {
      final list = item as List<dynamic>;
      return PricePoint(
        timestamp: DateTime.fromMillisecondsSinceEpoch(list[0] as int),
        price: (list[1] as num).toDouble(),
      );
    }).toList();

    return MarketChart(prices: prices);
  }
}

class PricePoint {
  final DateTime timestamp;
  final double price;

  PricePoint({
    required this.timestamp,
    required this.price,
  });
}