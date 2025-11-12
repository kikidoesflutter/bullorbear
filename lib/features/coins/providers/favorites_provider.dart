import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider extends ChangeNotifier {
  Set<String> _favoriteIds = {};
  static const String _favoritesKey = 'favorite_coins';

  Set<String> get favoriteIds => _favoriteIds;

  FavoritesProvider() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];
    _favoriteIds = favorites.toSet();
    notifyListeners();
  }

  Future<void> toggleFavorite(String coinId) async {
    if (_favoriteIds.contains(coinId)) {
      _favoriteIds.remove(coinId);
    } else {
      _favoriteIds.add(coinId);
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, _favoriteIds.toList());
    notifyListeners();
  }

  bool isFavorite(String coinId) {
    return _favoriteIds.contains(coinId);
  }

  Future<void> clearFavorites() async {
    _favoriteIds.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_favoritesKey);
    notifyListeners();
  }
}