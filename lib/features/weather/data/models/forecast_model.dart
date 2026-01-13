import 'package:json_annotation/json_annotation.dart';

part 'forecast_model.g.dart';

@JsonSerializable()
class ForecastResponse {
  final List<ForecastItem> list;
  final CityInfo city;

  const ForecastResponse({
    required this.list,
    required this.city,
  });

  factory ForecastResponse.fromJson(Map<String, dynamic> json) =>
      _$ForecastResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ForecastResponseToJson(this);
}

@JsonSerializable()
class ForecastItem {
  final int dt;
  final MainForecast main;
  final List<WeatherInfo> weather;
  final Wind wind;

  @JsonKey(name: 'dt_txt')
  final String? dtTxt;

  const ForecastItem({
    required this.dt,
    required this.main,
    required this.weather,
    required this.wind,
    this.dtTxt,
  });

  factory ForecastItem.fromJson(Map<String, dynamic> json) =>
      _$ForecastItemFromJson(json);

  Map<String, dynamic> toJson() => _$ForecastItemToJson(this);

  DateTime get dateTime => DateTime.fromMillisecondsSinceEpoch(dt * 1000);
}

@JsonSerializable()
class MainForecast {
  final double temp;

  @JsonKey(name: 'temp_min')
  final double tempMin;

  @JsonKey(name: 'temp_max')
  final double tempMax;

  final int humidity;

  const MainForecast({
    required this.temp,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
  });

  factory MainForecast.fromJson(Map<String, dynamic> json) =>
      _$MainForecastFromJson(json);

  Map<String, dynamic> toJson() => _$MainForecastToJson(this);
}

@JsonSerializable()
class WeatherInfo {
  final String main;
  final String description;
  final String icon;

  const WeatherInfo({
    required this.main,
    required this.description,
    required this.icon,
  });

  factory WeatherInfo.fromJson(Map<String, dynamic> json) =>
      _$WeatherInfoFromJson(json);

  Map<String, dynamic> toJson() => _$WeatherInfoToJson(this);
}

@JsonSerializable()
class Wind {
  final double speed;

  const Wind({required this.speed});

  factory Wind.fromJson(Map<String, dynamic> json) => _$WindFromJson(json);

  Map<String, dynamic> toJson() => _$WindToJson(this);
}

@JsonSerializable()
class CityInfo {
  final String name;
  final String country;

  const CityInfo({
    required this.name,
    required this.country,
  });

  factory CityInfo.fromJson(Map<String, dynamic> json) =>
      _$CityInfoFromJson(json);

  Map<String, dynamic> toJson() => _$CityInfoToJson(this);
}

// Domain models for UI
class HourlyForecast {
  final DateTime time;
  final double temperature;
  final String icon;

  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.icon,
  });

  String get timeString {
    final hour = time.hour;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour $period';
  }
}

class DailyForecast {
  final String day;
  final double maxTemp;
  final double minTemp;
  final String icon;
  final String condition;

  const DailyForecast({
    required this.day,
    required this.maxTemp,
    required this.minTemp,
    required this.icon,
    required this.condition,
  });
}

class AgriculturalAlert {
  final String type;
  final String title;
  final String description;
  final AlertPriority priority;

  const AgriculturalAlert({
    required this.type,
    required this.title,
    required this.description,
    required this.priority,
  });
}

enum AlertPriority { low, high }
