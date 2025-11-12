import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../models/coin.dart';
import '../../../models/coin_detail.dart';
import '../../../models/market_chart.dart';
import '../../../services/api_service.dart';
import '../../../services/cache_service.dart';

enum LoadingState { idle, loading, loaded, error }

class CoinProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final CacheService _cacheService = CacheService();

  List<Coin> _coins = [];
  List<Coin> _filteredCoins = [];
  CoinDetail? _selectedCoinDetail;
  MarketChart? _marketChart;
  LoadingState _loadingState = LoadingState.idle;
  LoadingState _searchLoadingState = LoadingState.idle;
  String? _errorMessage;
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isSearching = false;
  Timer? _backgroundSyncTimer;
  bool _isBackgroundSyncEnabled = true;
  DateTime? _lastApiCallTime;
  static const Duration _apiThrottleDuration = Duration(seconds: 10);

  List<Coin> get coins => _isSearching ? _filteredCoins : _coins;
  CoinDetail? get selectedCoinDetail => _selectedCoinDetail;
  MarketChart? get marketChart => _marketChart;
  LoadingState get loadingState => _loadingState;
  LoadingState get searchLoadingState => _searchLoadingState;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  bool get isSearching => _isSearching;
  bool get isBackgroundSyncEnabled => _isBackgroundSyncEnabled;

  void startBackgroundSync() {
    _backgroundSyncTimer?.cancel();
    _backgroundSyncTimer = Timer.periodic(
      const Duration(minutes: 5),
      (timer) {
        if (_isBackgroundSyncEnabled && !_isSearching) {
          _backgroundRefresh();
        }
      },
    );
  }

  void stopBackgroundSync() {
    _backgroundSyncTimer?.cancel();
    _backgroundSyncTimer = null;
  }
  void toggleBackgroundSync(bool enabled) {
    _isBackgroundSyncEnabled = enabled;
    if (enabled) {
      startBackgroundSync();
    } else {
      stopBackgroundSync();
    }
    notifyListeners();
  }
  bool _canMakeApiCall() {
    if (_lastApiCallTime == null) return true;
    return DateTime.now().difference(_lastApiCallTime!) >= _apiThrottleDuration;
  }

  void _updateApiCallTime() {
    _lastApiCallTime = DateTime.now();
  }

  Future<void> _backgroundRefresh() async {
    if (!_canMakeApiCall()) {
      debugPrint('Skipping background sync - too soon since last API call');
      return;
    }
    
    try {
      _updateApiCallTime();
      final newCoins = await _apiService.getCoins(page: 1);
      if (newCoins.isNotEmpty) {
        _coins = newCoins;
        await _cacheService.cacheCoins(
          json.encode(newCoins.map((coin) => coin.toJson()).toList()),
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Background sync failed: $e');
    }
  }

  Future<void> fetchCoins({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _coins.clear();
      _hasMore = true;
    }

    if (_loadingState == LoadingState.loading) return;
    if (!refresh && !_canMakeApiCall()) {
      debugPrint('Skipping fetch - too soon since last API call');
      return;
    }

    _loadingState = LoadingState.loading;
    _errorMessage = null;
    notifyListeners();

    try {

      if (_currentPage == 1 && !refresh) {
        final cachedData = await _cacheService.getCachedCoins();
        if (cachedData != null) {
          final List<dynamic> jsonData = json.decode(cachedData);
          _coins = jsonData.map((json) => Coin.fromJson(json)).toList();
          _loadingState = LoadingState.loaded;
          notifyListeners();
          return;
        }
      }

      _updateApiCallTime();
      final newCoins = await _apiService.getCoins(page: _currentPage);
      
      if (newCoins.isEmpty) {
        _hasMore = false;
      } else {
        if (_currentPage == 1) {
          _coins = newCoins;
          await _cacheService.cacheCoins(
            json.encode(newCoins.map((coin) => coin.toJson()).toList()),
          );
        } else {
          _coins.addAll(newCoins);
        }
        _currentPage++;
      }

      _loadingState = LoadingState.loaded;
      _errorMessage = null;
    } catch (e) {
      _loadingState = LoadingState.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      if (_coins.isEmpty) {
        final cachedData = await _cacheService.getCachedCoins();
        if (cachedData != null) {
          final List<dynamic> jsonData = json.decode(cachedData);
          _coins = jsonData.map((json) => Coin.fromJson(json)).toList();
          _loadingState = LoadingState.loaded;
          _errorMessage = 'Showing cached data. ${_errorMessage}';
        }
      }
    }

    notifyListeners();
  }

  Future<void> fetchCoinDetail(String coinId) async {
    _selectedCoinDetail = null;
    _marketChart = null;
    _loadingState = LoadingState.loading;
    _errorMessage = null;
    notifyListeners();
    if (!_canMakeApiCall()) {
      await Future.delayed(_apiThrottleDuration);
    }

    try {
      _updateApiCallTime();
      _selectedCoinDetail = await _apiService.getCoinDetail(coinId);
      _loadingState = LoadingState.loaded;
      _errorMessage = null;
    } catch (e) {
      _loadingState = LoadingState.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }

    notifyListeners();
  }

  Future<void> fetchMarketChart(String coinId, int days) async {
    if (!_canMakeApiCall()) {
      await Future.delayed(_apiThrottleDuration);
    }
    
    try {
      _updateApiCallTime();
      _marketChart = await _apiService.getMarketChart(coinId, days: days);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> searchCoins(String query) async {
    if (query.isEmpty) {
      _filteredCoins = [];
      _isSearching = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _searchLoadingState = LoadingState.loading;
    notifyListeners();
    if (!_canMakeApiCall()) {
      await Future.delayed(_apiThrottleDuration);
    }

    try {
      _updateApiCallTime();
      _filteredCoins = await _apiService.searchCoins(query);
      _searchLoadingState = LoadingState.loaded;
    } catch (e) {
      _searchLoadingState = LoadingState.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }

    notifyListeners();
  }

  void clearSearch() {
    _filteredCoins = [];
    _isSearching = false;
    _searchLoadingState = LoadingState.idle;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _backgroundSyncTimer?.cancel();
    super.dispose();
  }
}