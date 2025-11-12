class CoinDetail {
  final String id;
  final String symbol;
  final String name;
  final String image;
  final String description;
  final double currentPrice;
  final double marketCap;
  final int marketCapRank;
  final double totalVolume;
  final double priceChangePercentage24h;
  final double? priceChangePercentage7d;
  final double? priceChangePercentage30d;
  final double? high24h;
  final double? low24h;
  final double? circulatingSupply;
  final double? totalSupply;
  final double? maxSupply;
  final double? ath;
  final double? athChangePercentage;
  final String? athDate;
  final double? atl;
  final double? atlChangePercentage;
  final String? atlDate;
  final String? homepage;
  final String? blockchainSite;

  CoinDetail({
    required this.id,
    required this.symbol,
    required this.name,
    required this.image,
    required this.description,
    required this.currentPrice,
    required this.marketCap,
    required this.marketCapRank,
    required this.totalVolume,
    required this.priceChangePercentage24h,
    this.priceChangePercentage7d,
    this.priceChangePercentage30d,
    this.high24h,
    this.low24h,
    this.circulatingSupply,
    this.totalSupply,
    this.maxSupply,
    this.ath,
    this.athChangePercentage,
    this.athDate,
    this.atl,
    this.atlChangePercentage,
    this.atlDate,
    this.homepage,
    this.blockchainSite,
  });

  factory CoinDetail.fromJson(Map<String, dynamic> json) {
    final marketData = json['market_data'] ?? {};
    final links = json['links'] ?? {};
    
    return CoinDetail(
      id: json['id'] ?? '',
      symbol: (json['symbol'] ?? '').toString().toUpperCase(),
      name: json['name'] ?? '',
      image: json['image']?['large'] ?? '',
      description: json['description']?['en'] ?? '',
      currentPrice: (marketData['current_price']?['usd'] ?? 0).toDouble(),
      marketCap: (marketData['market_cap']?['usd'] ?? 0).toDouble(),
      marketCapRank: json['market_cap_rank'] ?? 0,
      totalVolume: (marketData['total_volume']?['usd'] ?? 0).toDouble(),
      priceChangePercentage24h:
          (marketData['price_change_percentage_24h'] ?? 0).toDouble(),
      priceChangePercentage7d:
          marketData['price_change_percentage_7d']?.toDouble(),
      priceChangePercentage30d:
          marketData['price_change_percentage_30d']?.toDouble(),
      high24h: marketData['high_24h']?['usd']?.toDouble(),
      low24h: marketData['low_24h']?['usd']?.toDouble(),
      circulatingSupply: marketData['circulating_supply']?.toDouble(),
      totalSupply: marketData['total_supply']?.toDouble(),
      maxSupply: marketData['max_supply']?.toDouble(),
      ath: marketData['ath']?['usd']?.toDouble(),
      athChangePercentage:
          marketData['ath_change_percentage']?['usd']?.toDouble(),
      athDate: marketData['ath_date']?['usd'],
      atl: marketData['atl']?['usd']?.toDouble(),
      atlChangePercentage:
          marketData['atl_change_percentage']?['usd']?.toDouble(),
      atlDate: marketData['atl_date']?['usd'],
      homepage: (links['homepage'] as List?)?.first ?? '',
      blockchainSite: (links['blockchain_site'] as List?)?.first ?? '',
    );
  }
}