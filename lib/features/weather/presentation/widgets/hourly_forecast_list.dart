import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../data/models/forecast_model.dart';

class HourlyForecastList extends StatelessWidget {
  final List<HourlyForecast> hourlyForecasts;

  const HourlyForecastList({
    super.key,
    required this.hourlyForecasts,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            'Next 24 Hours',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        SizedBox(
          height: 160.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            itemCount: hourlyForecasts.length,
            itemBuilder: (context, index) {
              final forecast = hourlyForecasts[index];
              return _HourlyForecastItem(
                forecast: forecast,
                maxTemp: hourlyForecasts
                    .map((e) => e.temperature)
                    .reduce((a, b) => a > b ? a : b),
                minTemp: hourlyForecasts
                    .map((e) => e.temperature)
                    .reduce((a, b) => a < b ? a : b),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HourlyForecastItem extends StatelessWidget {
  final HourlyForecast forecast;
  final double maxTemp;
  final double minTemp;

  const _HourlyForecastItem({
    required this.forecast,
    required this.maxTemp,
    required this.minTemp,
  });

  @override
  Widget build(BuildContext context) {
    final tempRange = maxTemp - minTemp;
    final normalizedHeight = tempRange > 0
        ? ((forecast.temperature - minTemp) / tempRange) * 50.h
        : 25.h;

    return Container(
      width: 70.w,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            forecast.timeString,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
          Image.network(
            'https://openweathermap.org/img/wn/${forecast.icon}.png',
            width: 28.w,
            height: 28.w,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return SizedBox(
                width: 28.w,
                height: 28.w,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: const Color(0xFF4CAF50),
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.wb_cloudy,
                size: 28.sp,
                color: Colors.grey,
              );
            },
          ),
          Column(
            children: [
              Container(
                width: 4.w,
                height: normalizedHeight.clamp(10.h, 50.h),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF4CAF50),
                      Color(0xFF81C784),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '${forecast.temperature.round()}°',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
