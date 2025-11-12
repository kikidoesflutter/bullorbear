import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_theme.dart';
import '../../coins/providers/coin_provider.dart';
import '../../coins/presentation/pages/coin_detail_pge.dart';
import '../../../services/connectivity_service.dart';
import '../../coins/providers/favorites_provider.dart';
import '../presentation/coin_list_item.dart';
import '../presentation/shimmer_loading.dart';
import '../presentation/error_view.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _showSearch = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<CoinProvider>();
      provider.fetchCoins();
      provider.startBackgroundSync();
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      final provider = context.read<CoinProvider>();
      if (!provider.isSearching && provider.hasMore && provider.loadingState != LoadingState.loading) {
        provider.fetchCoins();
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            if (_showSearch) _buildSearchBar(),
            _buildConnectionBanner(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bull or Bear',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Track your crypto portfolio',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: Icon(
              _showSearch ? Icons.close : Icons.search,
              color: AppTheme.textPrimaryColor,
            ),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchController.clear();
                  context.read<CoinProvider>().clearSearch();
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Consumer<CoinProvider>(
        builder: (context, provider, _) {
          return TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search coins by name, symbol, or ID...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (provider.searchLoadingState == LoadingState.loading)
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                        IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            context.read<CoinProvider>().clearSearch();
                          },
                        ),
                      ],
                    )
                  : null,
            ),
            onChanged: (value) {
              if (_debounce?.isActive ?? false) _debounce!.cancel();
              _debounce = Timer(const Duration(milliseconds: 500), () {
                context.read<CoinProvider>().searchCoins(value);
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildConnectionBanner() {
    return Consumer<ConnectivityService>(
      builder: (context, connectivity, _) {
        if (connectivity.isConnected) return const SizedBox.shrink();
        
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: AppTheme.warningColor,
          child: Row(
            children: [
              const Icon(Icons.wifi_off, size: 20, color: Colors.black87),
              const SizedBox(width: 8),
              Text(
                'No internet connection',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    return Consumer<CoinProvider>(
      builder: (context, provider, _) {
        if (provider.loadingState == LoadingState.loading &&
            provider.coins.isEmpty) {
          return const ShimmerLoading();
        }

        if (provider.loadingState == LoadingState.error &&
            provider.coins.isEmpty) {
          return ErrorView(
            message: provider.errorMessage ?? 'An error occurred',
            onRetry: () => provider.fetchCoins(refresh: true),
          );
        }

        if (provider.coins.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off,
                  size: 64,
                  color: AppTheme.textSecondaryColor,
                ),
                const SizedBox(height: 16),
                Text(
                  'No coins found',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.fetchCoins(refresh: true),
          color: AppTheme.primaryColor,
          child: ListView.builder(
            controller: provider.isSearching ? null : _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: provider.coins.length +
                (!provider.isSearching && provider.hasMore && provider.loadingState == LoadingState.loading
                    ? 1
                    : 0),
            itemBuilder: (context, index) {
              if (index >= provider.coins.length) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                );
              }

              final coin = provider.coins[index];
              return CoinListItem(
                coin: coin,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CoinDetailPage(coinId: coin.id),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}