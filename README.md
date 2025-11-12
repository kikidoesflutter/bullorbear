 # 🐂🐻 Bull or Bear - Crypto Wallet App

A modern, feature-rich cryptocurrency tracking application built with Flutter. Track real-time crypto prices, view detailed charts, and manage your favorite coins with a beautiful Web3-inspired UI.

![Flutter](https://img.shields.io/badge/Flutter-3.9.2-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)

## ✨ Features

### Core Features
- 📊 **Real-time Crypto Prices** - Live cryptocurrency prices from CoinGecko API
- 📈 **Interactive Price Charts** - Beautiful line charts with multiple time ranges (24H, 7D, 30D, 90D, 1Y)
- 🔍 **Search Functionality** - Quick search through 100+ cryptocurrencies
- ⭐ **Favorites System** - Save and track your favorite coins
- 📱 **Infinite Scroll** - Seamless pagination for browsing coins
- 🔄 **Pull to Refresh** - Easy data refresh with pull-down gesture

### Technical Features
- 🌐 **Offline Support** - Cached data for offline viewing
- 📡 **Network Status Monitoring** - Real-time connectivity detection
- ⚡ **Error Handling** - Graceful error states with retry options
- 💾 **Local Caching** - 5-minute cache to reduce API calls
- 🎨 **Modern Web3 UI** - Dark theme with gradient accents
- 🔄 **State Management** - Provider pattern for reactive updates
- 📦 **Clean Architecture** - Feature-based folder structure


## 📥 Download APK

https://github.com/kikidoesflutter/bullorbear/releases/download/bullorbear/app-release.apk

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK (3.0 or higher)
- Android Studio / VS Code
- Android SDK (for Android builds)
- Xcode (for iOS builds, macOS only)

### Building for Release

#### Android APK
```bash
flutter build apk --release
```
The APK will be located at: `build/app/outputs/flutter-apk/app-release.apk`

#### Android App Bundle
```bash
flutter build appbundle --release
```

#### iOS
```bash
flutter build ios --release
```

## 🏗️ Project Structure

```bash
lib/
├── core/
│   ├── app_theme.dart         
│   ├── constants/
│   │   └── app_constants.dart  
│   └── services/
│       ├── api_service.dart    
│       ├── cache_service.dart  
│       └── connectivity_service.dart  
├── models/
│   ├── coin.dart              
│   ├── coin_detail.dart        
│   └── market_chart.dart       
├── features/
│   ├── home/
│   │   ├── pages/
│   │   │   └── home_page.dart  
│   │   └── presentation/
│   │       ├── coin_list_item.dart    
│   │       ├── shimmer_loading.dart   
│   │       └── error_view.dart        
│   └── coins/
│       ├── providers/
│       │   └── coin_provider.dart     
│       └── presentation/
│           ├── pages/
│           │   └── coin_detail_page.dart  
│           └── widgets/
│               ├── price_chart.dart      
│               ├── coin_stats.dart        
│               └── time_range_selector.dart  
├── providers/
│   └── favorites_provider.dart  
├── utils/
│   └── formatters.dart         
└── main.dart                    
```

## 📚 Dependencies

### Core
- `flutter` - UI framework
- `provider` - State management
- `http` - API requests

### UI/UX
- `google_fonts` - Custom fonts
- `cached_network_image` - Image caching
- `shimmer` - Loading animations
- `fl_chart` - Chart visualization

### Data & Storage
- `shared_preferences` - Local storage
- `connectivity_plus` - Network monitoring
- `intl` - Internationalization

## 🔌 API Integration

This app uses the **CoinGecko API** (free tier) for cryptocurrency data:
- Base URL: `https://api.coingecko.com/api/v3`
- Rate limit: ~50 calls/minute

### API Endpoints Used
1. `/coins/markets` - List of coins with market data
2. `/coins/{id}` - Detailed coin information
3. `/coins/{id}/market_chart` - Historical price data

## 🐛 Known Issues

- CoinGecko free API has rate limits - app implements caching to minimize calls
- Chart may take a moment to load on slower connections

## 🔮 Future Enhancements

- [ ] Portfolio tracking with holdings
- [ ] Price alerts and notifications
- [ ] Multiple currency support
- [ ] Dark/Light theme toggle
- [ ] Watchlist management
- [ ] News integration
- [ ] Social sentiment analysis
- [ ] Widget support

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Your Name**
- GitHub: [@kikidoesflutter]
- Email: oyekolaokikiolami@gmail.com

