# Revin Krishi - Agricultural Assistant App

A Flutter application providing weather insights and crop management tools for farmers.

**Figma Design**: https://www.figma.com/design/TpWCzkAt19okXStBYAcuQv/Untitled?node-id=2-1083&t=gM99hC3MEk0KTQbT-1

---

## Overview

Revin Krishi helps farmers make better decisions by providing real-time weather data, crop information, and daily agricultural advisories.

## Features

- **Dashboard**: Personalized greeting, weather summary, active crops, and daily tasks
- **Weather Insights**: Current weather, 24-hour forecast, 7-day forecast, and agricultural alerts
- **Crop Explorer**: Browse and search agricultural crops with detailed information
- **Crop Details**: Watering schedules, fertilizer recommendations, and care guides
- **Profile Management**: User and farm details with mandatory profile setup

## Architecture

The app follows Clean Architecture with three layers:

**Data Layer**
- Retrofit API services for type-safe HTTP calls
- Repository pattern for data access
- JSON serialization for models

**Domain Layer**
- Business entities and use cases
- Clean separation from data sources

**Presentation Layer**
- BLoC pattern for state management
- Reusable widgets and responsive design

## Project Structure

```
lib/
├── core/                    # Shared functionality
│   ├── config/             # App configuration
│   ├── di/                 # Dependency injection
│   ├── network/            # HTTP client
│   ├── services/           # Location & storage
│   ├── theme/              # App theme
│   └── widgets/            # Reusable components
│
└── features/               # Feature modules
    ├── dashboard/
    ├── weather/
    ├── explorer/
    ├── crop_detail/
    ├── profile/
    └── navigation/
```

Each feature follows the same structure: data/domain/presentation

## Tech Stack

- **State Management**: flutter_bloc
- **Networking**: dio, retrofit
- **Dependency Injection**: get_it
- **Storage**: shared_preferences
- **Location**: geolocator, geocoding
- **UI**: flutter_screenutil, google_fonts, shimmer

## Setup & Installation

```bash
# Install dependencies
flutter pub get

# Setup API keys (create .env file)
# Add your OpenWeatherMap and Perenual API keys

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# Run
flutter run
```

## APIs Used

- **OpenWeatherMap**: Weather data and forecasts
- **Perenual**: Plant and crop information

## Responsive Design

The app uses flutter_screenutil to ensure consistent sizing across all devices:
- Adapts to different screen sizes
- Scales fonts appropriately
- Maintains aspect ratios

## State Management Flow

```
User Action → Event → BLoC → Repository → API
                ↓                          ↓
          Loading State              JSON Response
                ↓                          ↓
            UI Update               Model Parsing
```

---

**Flutter Assessment - F1**
*Revin Techno Solutions Private Limited*
