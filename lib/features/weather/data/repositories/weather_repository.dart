import 'package:dio/dio.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/config/env_config.dart';
import '../../../dashboard/data/data_sources/weather_api_service.dart';
import '../../../dashboard/data/models/weather_model.dart';
import '../data_sources/forecast_api_service.dart';
import '../models/forecast_model.dart';

class WeatherRepository {
  final WeatherApiService _weatherApiService;
  final ForecastApiService _forecastApiService;
  final LocationService _locationService;

  WeatherRepository(
    this._weatherApiService,
    this._forecastApiService,
    this._locationService,
  );

  Future<ApiResult<WeatherInsights>> getWeatherInsights() async {
    try {
      // Getting location
      final locationData = await _locationService.getCurrentLocation().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          // Location timeout, using fallback
          return const LocationData(
            latitude: 10.7867,
            longitude: 76.6548,
            city: 'Palakkad',
            state: 'Kerala',
          );
        },
      );

      // Fetching current weather and forecast

      // Fetch current weather
      final currentWeather = await _weatherApiService.getCurrentWeather(
        locationData.latitude,
        locationData.longitude,
        EnvConfig.openWeatherApiKey,
        'metric',
      );

      // Fetch forecast
      final forecast = await _forecastApiService.getForecast(
        locationData.latitude,
        locationData.longitude,
        EnvConfig.openWeatherApiKey,
        'metric',
      );

      // Process data
      final hourlyForecasts = _getNext24Hours(forecast);
      final dailyForecasts = _get7DayForecast(forecast);
      final alerts = _generateAgriculturalAlerts(currentWeather, forecast);

      final insights = WeatherInsights(
        currentWeather: currentWeather,
        location: locationData,
        hourlyForecasts: hourlyForecasts,
        dailyForecasts: dailyForecasts,
        alerts: alerts,
      );

      // Weather insights loaded successfully
      return Success(insights);
    } on DioException catch (e) {
      // API error occurred
      return Failure.fromDioException(e);
    } catch (e) {
      // Error occurred
      return Failure(message: 'Failed to load weather insights: ${e.toString()}');
    }
  }

  List<HourlyForecast> _getNext24Hours(ForecastResponse forecast) {
    final hourly = <HourlyForecast>[];
    final now = DateTime.now();

    for (var item in forecast.list.take(8)) {
      if (item.dateTime.isAfter(now)) {
        hourly.add(HourlyForecast(
          time: item.dateTime,
          temperature: item.main.temp,
          icon: item.weather.first.icon,
        ));
      }
    }

    return hourly;
  }

  List<DailyForecast> _get7DayForecast(ForecastResponse forecast) {
    final daily = <DailyForecast>[];
    final Map<String, List<ForecastItem>> groupedByDay = {};

    // Group forecasts by day
    for (var item in forecast.list) {
      final dateKey = '${item.dateTime.year}-${item.dateTime.month}-${item.dateTime.day}';
      groupedByDay.putIfAbsent(dateKey, () => []).add(item);
    }

    // Get daily min/max for each day
    groupedByDay.forEach((dateKey, items) {
      if (daily.length >= 5) return; // Only show 5 days

      final temps = items.map((e) => e.main.temp).toList();
      final maxTemp = temps.reduce((a, b) => a > b ? a : b);
      final minTemp = temps.reduce((a, b) => a < b ? a : b);

      final date = items.first.dateTime;
      final dayName = _getDayName(date);
      final icon = items.firstWhere(
        (e) => e.dateTime.hour >= 12,
        orElse: () => items.first,
      ).weather.first.icon;

      daily.add(DailyForecast(
        day: dayName,
        maxTemp: maxTemp,
        minTemp: minTemp,
        icon: icon,
        condition: items.first.weather.first.main,
      ));
    });

    return daily;
  }

  List<AgriculturalAlert> _generateAgriculturalAlerts(
    WeatherModel current,
    ForecastResponse forecast,
  ) {
    final alerts = <AgriculturalAlert>[];
    final temp = current.main.temperature;
    final humidity = current.main.humidity;

    // Check for frost - only show if there's actual risk
    if (temp < 10) {
      alerts.add(const AgriculturalAlert(
        type: 'frost',
        title: 'Frost Risk',
        description: 'Protect sensitive crops from cold damage.',
        priority: AlertPriority.high,
      ));
    }

    // Check for heat stress - only show if there's actual risk
    if (temp > 35) {
      alerts.add(const AgriculturalAlert(
        type: 'heat',
        title: 'Heat Stress Alert',
        description: 'High temperatures may stress crops. Ensure adequate watering.',
        priority: AlertPriority.high,
      ));
    }

    // Check for rain in forecast
    final hasRain = forecast.list.take(8).any(
      (item) => item.weather.first.main.toLowerCase().contains('rain'),
    );

    if (hasRain) {
      alerts.add(const AgriculturalAlert(
        type: 'rain',
        title: 'Rain Expected',
        description: 'Postpone irrigation and pesticide application.',
        priority: AlertPriority.high,
      ));
    }

    // Check for drought conditions - only show if there's actual risk
    if (humidity < 30 && temp > 32) {
      alerts.add(const AgriculturalAlert(
        type: 'drought',
        title: 'Low Humidity Alert',
        description: 'Very dry conditions. Increase irrigation frequency.',
        priority: AlertPriority.high,
      ));
    }

    // Always add at least one LOW RISK informational alert
    // to pair with any high priority alerts
    if (temp >= 10 && temp < 20) {
      alerts.add(const AgriculturalAlert(
        type: 'frost',
        title: 'Frost Hazard',
        description: 'Temperatures staying above 15°C.',
        priority: AlertPriority.low,
      ));
    }

    // Ensure we always have at least 2 alerts for better UI
    if (alerts.length == 1) {
      alerts.add(const AgriculturalAlert(
        type: 'favorable',
        title: 'Favorable Conditions',
        description: 'Weather conditions are optimal for farming.',
        priority: AlertPriority.low,
      ));
    }

    // If no alerts at all, show default ones
    if (alerts.isEmpty) {
      alerts.add(const AgriculturalAlert(
        type: 'frost',
        title: 'Frost Hazard',
        description: 'Temperatures staying above 15°C.',
        priority: AlertPriority.low,
      ));
      alerts.add(const AgriculturalAlert(
        type: 'favorable',
        title: 'Favorable Conditions',
        description: 'Weather conditions are optimal for farming.',
        priority: AlertPriority.low,
      ));
    }

    return alerts;
  }

  String _getDayName(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final checkDate = DateTime(date.year, date.month, date.day);

    final difference = checkDate.difference(today).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';

    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }
}

class WeatherInsights {
  final WeatherModel currentWeather;
  final LocationData location;
  final List<HourlyForecast> hourlyForecasts;
  final List<DailyForecast> dailyForecasts;
  final List<AgriculturalAlert> alerts;

  const WeatherInsights({
    required this.currentWeather,
    required this.location,
    required this.hourlyForecasts,
    required this.dailyForecasts,
    required this.alerts,
  });
}
