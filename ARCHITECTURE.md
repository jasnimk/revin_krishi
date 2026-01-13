# Architecture Documentation

## Clean Architecture Overview

This project follows Clean Architecture principles with clear separation of concerns:

```
┌─────────────────────────────────────────────────────────────┐
│                     Presentation Layer                      │
│  (UI, Widgets, BLoC/Cubit, Pages)                          │
│  - User Interface Components                                │
│  - State Management (BLoC Pattern)                          │
│  - User Interaction Handling                                │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ↓
┌─────────────────────────────────────────────────────────────┐
│                      Domain Layer                           │
│  (Entities, Business Logic)                                 │
│  - Core Business Rules                                      │
│  - Platform Independent                                     │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ↓
┌─────────────────────────────────────────────────────────────┐
│                       Data Layer                            │
│  (Repositories, Data Sources, Models)                       │
│  - API Services (Retrofit)                                  │
│  - Data Models (JSON Serialization)                         │
│  - Repository Pattern                                       │
└─────────────────────────────────────────────────────────────┘
```

## Directory Structure

```
lib/
├── core/                           # Shared Infrastructure
│   ├── config/
│   │   └── env_config.dart        # Environment variables
│   ├── di/
│   │   └── injection_container.dart # Dependency injection setup
│   ├── models/
│   │   └── user_profile.dart      # Shared domain models
│   ├── network/
│   │   ├── api_result.dart        # Generic Result<T> wrapper
│   │   ├── dio_client.dart        # HTTP client configuration
│   │   └── interceptors/
│   │       └── logging_interceptor.dart
│   ├── services/
│   │   ├── location_service.dart  # GPS & geocoding
│   │   └── storage_service.dart   # Local persistence
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   └── app_theme.dart
│   └── widgets/                    # Reusable components
│       ├── custom_button.dart
│       ├── custom_snackbar.dart
│       └── loading_view.dart
│
└── features/                       # Feature Modules
    ├── dashboard/
    │   ├── data/
    │   │   ├── data_sources/
    │   │   │   └── weather_api_service.dart    # Retrofit API
    │   │   ├── models/                         # JSON models
    │   │   │   ├── weather_model.dart
    │   │   │   ├── crop_summary_model.dart
    │   │   │   ├── advisory_model.dart
    │   │   │   └── task_model.dart
    │   │   └── repositories/
    │   │       └── dashboard_repository.dart   # Data access
    │   ├── domain/
    │   │   └── entities/
    │   │       └── dashboard_data.dart         # Business entity
    │   └── presentation/
    │       ├── bloc/                           # State management
    │       │   ├── dashboard_bloc.dart
    │       │   ├── dashboard_event.dart
    │       │   └── dashboard_state.dart
    │       ├── pages/
    │       │   └── dashboard_page.dart
    │       └── widgets/
    │           ├── weather_card.dart
    │           ├── crop_card.dart
    │           ├── advisory_card.dart
    │           └── shimmer/
    │               └── dashboard_shimmer.dart
    │
    ├── weather/
    │   ├── data/
    │   │   ├── data_sources/
    │   │   │   └── forecast_api_service.dart
    │   │   ├── models/
    │   │   │   └── forecast_model.dart
    │   │   └── repositories/
    │   │       └── weather_repository.dart
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── weather_bloc.dart
    │       │   ├── weather_event.dart
    │       │   └── weather_state.dart
    │       ├── pages/
    │       │   └── weather_page.dart
    │       └── widgets/
    │           ├── current_weather_card.dart
    │           ├── hourly_forecast_list.dart
    │           ├── daily_forecast_list.dart
    │           └── agricultural_alerts_section.dart
    │
    ├── explorer/
    │   ├── data/
    │   │   ├── data_sources/
    │   │   │   └── crop_api_service.dart
    │   │   ├── models/
    │   │   │   └── crop_model.dart
    │   │   └── repositories/
    │   │       └── crop_explorer_repository.dart
    │   └── presentation/
    │       ├── bloc/
    │       ├── pages/
    │       │   └── crop_explorer_page.dart
    │       └── widgets/
    │           ├── crop_card.dart
    │           └── shimmer/
    │
    ├── crop_detail/
    │   ├── data/
    │   │   ├── models/
    │   │   │   └── crop_detail_model.dart
    │   │   └── repositories/
    │   │       └── crop_detail_repository.dart
    │   └── presentation/
    │       ├── bloc/
    │       ├── pages/
    │       │   └── crop_detail_page.dart
    │       └── widgets/
    │           ├── crop_header.dart
    │           ├── metric_card.dart
    │           ├── fertilizer_section.dart
    │           └── irrigation_advisory_card.dart
    │
    ├── profile/
    │   └── presentation/
    │       ├── pages/
    │       │   └── profile_page.dart
    │       └── widgets/
    │           └── profile_collection_sheet.dart
    │
    └── navigation/
        ├── cubit/
        │   └── navigation_cubit.dart
        └── presentation/
            └── pages/
                └── main_page.dart
```

## Data Flow

### 1. User Interaction
```
User Tap → Widget → Event
```

### 2. State Management (BLoC Pattern)
```
Event → BLoC → Repository → API Service
                    ↓
                Repository → Entity
                    ↓
                BLoC → New State
                    ↓
                Widget → UI Update
```

### 3. Example: Loading Weather
```
WeatherPage
    ↓
LoadWeatherInsights Event
    ↓
WeatherBloc (emits WeatherLoading)
    ↓
WeatherRepository
    ↓
ForecastApiService (Retrofit)
    ↓
OpenWeatherMap API
    ↓
JSON Response
    ↓
ForecastModel (json_serializable)
    ↓
WeatherInsights Entity
    ↓
WeatherBloc (emits WeatherLoaded)
    ↓
WeatherPage (rebuilds with data)
```

## Key Design Patterns

### 1. Repository Pattern
- Abstracts data sources from business logic
- Provides clean interface for data access
- Handles error cases and fallbacks

Example:
```dart
class DashboardRepository {
  final WeatherApiService _weatherApiService;
  final CropApiService _cropApiService;
  
  Future<ApiResult<DashboardData>> getDashboardData() async {
    // Fetch from multiple sources
    // Handle errors
    // Return unified entity
  }
}
```

### 2. BLoC Pattern
- Unidirectional data flow
- Predictable state management
- Testable business logic

Example:
```dart
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository repository;
  
  on<LoadDashboard>((event, emit) async {
    emit(DashboardLoading());
    final result = await repository.getDashboardData();
    result.when(
      success: (data) => emit(DashboardLoaded(data)),
      failure: (error) => emit(DashboardError(error)),
    );
  });
}
```

### 3. Dependency Injection
- Uses get_it for service locator pattern
- Centralized dependency registration
- Easy to test and swap implementations

Example:
```dart
final getIt = GetIt.instance;

void setupDependencyInjection() {
  // Services
  getIt.registerLazySingleton(() => StorageService());
  getIt.registerLazySingleton(() => LocationService());
  
  // Repositories
  getIt.registerFactory(() => DashboardRepository(
    getIt(), getIt(), getIt()
  ));
  
  // BLoCs
  getIt.registerFactory(() => DashboardBloc(getIt()));
}
```

## Network Layer

### Retrofit API Services
Type-safe HTTP client with code generation:

```dart
@RestApi(baseUrl: 'https://api.openweathermap.org/data/2.5')
abstract class WeatherApiService {
  factory WeatherApiService(Dio dio) = _WeatherApiService;
  
  @GET('/weather')
  Future<WeatherModel> getCurrentWeather(
    @Query('lat') double latitude,
    @Query('lon') double longitude,
    @Query('appid') String apiKey,
    @Query('units') String units,
  );
}
```

### Error Handling
```dart
class ApiResult<T> {
  // Success or Failure
}

repository.getData().when(
  success: (data) => handleSuccess(data),
  failure: (error) => handleError(error),
);
```

## Responsive Design

Uses `flutter_screenutil` for consistent sizing:

```dart
Container(
  width: 100.w,      // 100 logical pixels width
  height: 50.h,      // 50 logical pixels height
  padding: EdgeInsets.all(16.w),
  child: Text(
    'Hello',
    style: TextStyle(
      fontSize: 14.sp,  // 14 scale-independent pixels
    ),
  ),
)
```

## State Management Philosophy

1. **Single Source of Truth**: State lives in BLoC
2. **Immutable State**: States are immutable objects
3. **Event-Driven**: All changes triggered by events
4. **Reactive UI**: UI rebuilds automatically on state changes

## Testing Strategy (Ready for Implementation)

- **Unit Tests**: Repository and BLoC logic
- **Widget Tests**: Individual widget behavior
- **Integration Tests**: Full user flows

## Security

- API keys in environment variables (`.env`)
- Centralized access via `EnvConfig`
- `.env` excluded from version control
- No hardcoded secrets in code

---

This architecture ensures:
- **Separation of Concerns**: Each layer has clear responsibilities
- **Testability**: Easy to test each layer independently
- **Scalability**: Easy to add new features
- **Maintainability**: Clear structure and patterns
- **Flexibility**: Easy to swap implementations
