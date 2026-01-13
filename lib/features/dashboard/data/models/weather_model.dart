import 'package:json_annotation/json_annotation.dart';

part 'weather_model.g.dart';

@JsonSerializable()
class WeatherModel {
  @JsonKey(name: 'main')
  final MainWeather main;

  @JsonKey(name: 'weather')
  final List<WeatherCondition> weather;

  @JsonKey(name: 'wind')
  final Wind? wind;

  const WeatherModel({
    required this.main,
    required this.weather,
    this.wind,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) =>
      _$WeatherModelFromJson(json);

  Map<String, dynamic> toJson() => _$WeatherModelToJson(this);
}

@JsonSerializable()
class MainWeather {
  @JsonKey(name: 'temp')
  final double temperature;

  @JsonKey(name: 'humidity')
  final int humidity;

  const MainWeather({
    required this.temperature,
    required this.humidity,
  });

  factory MainWeather.fromJson(Map<String, dynamic> json) =>
      _$MainWeatherFromJson(json);

  Map<String, dynamic> toJson() => _$MainWeatherToJson(this);
}

@JsonSerializable()
class WeatherCondition {
  @JsonKey(name: 'main')
  final String condition;

  @JsonKey(name: 'icon')
  final String icon;

  const WeatherCondition({
    required this.condition,
    required this.icon,
  });

  factory WeatherCondition.fromJson(Map<String, dynamic> json) =>
      _$WeatherConditionFromJson(json);

  Map<String, dynamic> toJson() => _$WeatherConditionToJson(this);
}

@JsonSerializable()
class Wind {
  @JsonKey(name: 'speed')
  final double speed;

  const Wind({
    required this.speed,
  });

  factory Wind.fromJson(Map<String, dynamic> json) =>
      _$WindFromJson(json);

  Map<String, dynamic> toJson() => _$WindToJson(this);
}
