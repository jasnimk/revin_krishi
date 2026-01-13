# Revin Krishi - Dashboard Setup

This is a clean Flutter Agritech application skeleton with a fully functional Dashboard feature demonstrating production-level architecture.

## Architecture

- **MVVM Pattern**: Feature-first architecture with separation of concerns
- **State Management**: BLoC (flutter_bloc)
- **Networking**: Dio + Retrofit
- **Dependency Injection**: GetIt
- **Code Generation**: json_serializable, retrofit_generator

## Project Structure

```
lib/
├── core/
│   ├── di/                    # Dependency injection
│   ├── network/               # Networking setup (Dio, Retrofit)
│   ├── services/              # Location service
│   ├── theme/                 # App colors, text styles, theme
│   └── widgets/               # Reusable UI widgets
└── features/
    └── dashboard/
        ├── data/
        │   ├── data_sources/  # Weather API service
        │   ├── models/        # Data models
        │   └── repositories/  # Dashboard repository
        ├── domain/
        │   └── entities/      # Domain entities
        └── presentation/
            ├── bloc/          # BLoC (events, states)
            ├── pages/         # Dashboard page
            └── widgets/       # Feature-specific widgets
```

## Setup Instructions

### 1. OpenWeatherMap API Key

Before running the app, you need to add your OpenWeatherMap API key:

1. Get a free API key from [OpenWeatherMap](https://openweathermap.org/api)
2. Open `lib/features/dashboard/data/repositories/dashboard_repository.dart`
3. Replace `YOUR_OPENWEATHERMAP_API_KEY` with your actual API key:

```dart
static const String _apiKey = 'your_actual_api_key_here';
```

### 2. Location Permissions

#### Android

The app is already configured for Android location permissions in `android/app/src/main/AndroidManifest.xml`.

#### iOS

Add the following to `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs your location to show weather and farming data for your area.</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>This app needs your location to show weather and farming data for your area.</string>
```

### 3. Run the App

```bash
flutter pub get
flutter run
```

## Dashboard Features

### Weather Section (API Integration)
- Fetches real-time weather using OpenWeatherMap API
- Shows temperature, humidity, weather condition
- Calculated rain chance based on weather condition
- Uses device GPS location or falls back to Palakkad, Kerala

### Active Crops (Mock Data)
- Displays crop cards with health status
- Shows growth stage, days since planting
- Harvest countdown
- Excellent/Monitor health indicators

### Daily Advisory (Derived Logic)
- Rule-based advisory generation from weather data
- Urgent alerts for irrigation needs
- Info alerts for other conditions

### Upcoming Tasks (Mock Data)
- Task list with icons and due dates
- Pest inspection, fertilizer application, etc.

## Key Technologies

- **Flutter 3.10+**
- **Dart 3.10+**
- **flutter_bloc** - State management
- **dio** - HTTP client
- **retrofit** - Type-safe API client
- **get_it** - Dependency injection
- **geolocator** - Location services
- **geocoding** - Reverse geocoding
- **flutter_screenutil** - Responsive UI
- **flutter_spinkit** - Loading animations
- **google_fonts** - Poppins font

## Notes

- Only weather data uses external API
- All other data (crops, tasks, advisory) uses mock/derived logic
- Clean, production-ready architecture
- Ready for extension with more features
- Proper error handling and loading states
