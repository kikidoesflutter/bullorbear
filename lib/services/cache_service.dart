import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static const String _coinsKey = 'cached_coins';
  static const String _timestampKey = 'cache_timestamp';
  static const Duration _cacheExpiry = Duration(minutes: 5);

  Future<void> cacheCoins(String data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_coinsKey, data);
    await prefs.setInt(_timestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  Future<String?> getCachedCoins() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt(_timestampKey);
    
    if (timestamp == null) return null;
    
    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    
    if (now.difference(cacheTime) > _cacheExpiry) {
      await clearCache();
      return null;
    }
    
    return prefs.getString(_coinsKey);
  }

  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_coinsKey);
    await prefs.remove(_timestampKey);
  }

  Future<bool> isCacheValid() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt(_timestampKey);
    
    if (timestamp == null) return false;
    
    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    
    return now.difference(cacheTime) <= _cacheExpiry;
  }
}