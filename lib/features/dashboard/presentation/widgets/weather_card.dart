import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/custom_card.dart';
import '../../data/models/weather_model.dart';
import 'weather_detail.dart';

class WeatherCard extends StatelessWidget {
  final WeatherModel weather;

  const WeatherCard({
    super.key,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    _getWeatherIcon(weather.weather.first.condition),
                    size: 40.sp,
                    color: AppColors.secondary,
                  ),
                  SizedBox(width: 12.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${weather.main.temperature.toInt()}°C',
                        style: TextStyle(
                          fontSize: 32.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        weather.weather.first.condition,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'TODAY',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Updated 9m ago',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: WeatherDetail(
                  icon: Icons.water_drop,
                  label: 'Humidity',
                  value: '${weather.main.humidity}%',
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: WeatherDetail(
                  icon: Icons.grain,
                  label: 'Rain Chance',
                  value: '${_calculateRainChance(weather.weather.first.condition)}%',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getWeatherIcon(String condition) {
    final c = condition.toLowerCase();
    if (c.contains('clear') || c.contains('sun')) return Icons.wb_sunny;
    if (c.contains('cloud')) return Icons.cloud;
    if (c.contains('rain')) return Icons.grain;
    if (c.contains('snow')) return Icons.ac_unit;
    if (c.contains('thunder')) return Icons.flash_on;
    return Icons.wb_cloudy;
  }

  int _calculateRainChance(String condition) {
    final c = condition.toLowerCase();
    if (c.contains('rain')) return 80;
    if (c.contains('drizzle')) return 60;
    if (c.contains('cloud')) return 30;
    return 20;
  }
}
