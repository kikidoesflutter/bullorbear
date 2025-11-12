import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/coin.dart';
import '../models/coin_detail.dart';
import '../models/market_chart.dart';

class ApiService {
  static const String baseUrl = 'https://api.coingecko.com/api/v3';
  static const Duration timeout = Duration(seconds: 30);

  Future<List<Coin>> getCoins({
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse(
              '$baseUrl/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=$perPage&page=$page&sparkline=false&price_change_percentage=24h',
            ),
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Coin.fromJson(json)).toList();
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded. Please try again later.');
      } else {
        throw Exception('Failed to load coins: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        throw Exception('Network error. Please check your connection.');
      }
      rethrow;
    }
  }

  Future<CoinDetail> getCoinDetail(String coinId) async {
    try {
      final response = await http
          .get(
            Uri.parse(
              '$baseUrl/coins/$coinId?localization=false&tickers=false&market_data=true&community_data=false&developer_data=false&sparkline=false',
            ),
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return CoinDetail.fromJson(data);
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded. Please try again later.');
      } else {
        throw Exception('Failed to load coin details: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        throw Exception('Network error. Please check your connection.');
      }
      rethrow;
    }
  }

  Future<MarketChart> getMarketChart(
    String coinId, {
    int days = 7,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse(
              '$baseUrl/coins/$coinId/market_chart?vs_currency=usd&days=$days',
            ),
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return MarketChart.fromJson(data);
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded. Please try again later.');
      } else {
        throw Exception('Failed to load market chart: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        throw Exception('Network error. Please check your connection.');
      }
      rethrow;
    }
  }

  Future<List<Coin>> searchCoins(String query) async {
    if (query.isEmpty) return [];
    
    try {

      final searchResponse = await http
          .get(
            Uri.parse('$baseUrl/search?query=$query'),
          )
          .timeout(timeout);

      if (searchResponse.statusCode == 200) {
        final searchData = json.decode(searchResponse.body);
        final coins = searchData['coins'] as List<dynamic>;
        
        if (coins.isEmpty) return [];
        final coinIds = coins
            .take(50)
            .map((coin) => coin['id'] as String)
            .join(',');
        final marketResponse = await http
            .get(
              Uri.parse(
                '$baseUrl/coins/markets?vs_currency=usd&ids=$coinIds&order=market_cap_desc&sparkline=false&price_change_percentage=24h',
              ),
            )
            .timeout(timeout);

        if (marketResponse.statusCode == 200) {
          final List<dynamic> data = json.decode(marketResponse.body);
          return data.map((json) => Coin.fromJson(json)).toList();
        } else {
          throw Exception('Failed to fetch market data: ${marketResponse.statusCode}');
        }
      } else if (searchResponse.statusCode == 429) {
        throw Exception('Rate limit exceeded. Please try again later.');
      } else {
        throw Exception('Failed to search coins: ${searchResponse.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        throw Exception('Network error. Please check your connection.');
      }
      rethrow;
    }
  }
}