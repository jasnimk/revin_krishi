import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/custom_snackbar.dart';
import '../../../../core/di/injection_container.dart';
import '../bloc/weather_bloc.dart';
import '../bloc/weather_event.dart';
import '../bloc/weather_state.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/hourly_forecast_list.dart';
import '../widgets/agricultural_alerts_section.dart';
import '../widgets/daily_forecast_list.dart';

class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<WeatherBloc>()..add(const LoadWeatherInsights()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.text),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Weather Insights',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
        ),
        body: BlocBuilder<WeatherBloc, WeatherState>(
          builder: (context, state) {
            if (state is WeatherLoading) {
              return const LoadingView();
            }

            if (state is WeatherError) {
              return ErrorStateView(
                message: state.message,
                onRetry: () {
                  context.read<WeatherBloc>().add(const LoadWeatherInsights());
                },
              );
            }

            if (state is WeatherLoaded) {
              final insights = state.insights;

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<WeatherBloc>().add(const LoadWeatherInsights());
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CurrentWeatherCard(
                        weather: insights.currentWeather,
                        locationName: '${insights.location.city}, ${insights.location.state}',
                      ),
                      SizedBox(height: 24.h),
                      Text(
                        'Next 24 Hours',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Hourly forecast',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.textLight,
                            ),
                          ),
                          TextButton(
                            onPressed: () => CustomSnackbar.comingSoon(context),
                            child: Text(
                              'view full details',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      HourlyForecastList(hourlyForecasts: insights.hourlyForecasts),
                      SizedBox(height: 24.h),
                      Text(
                        'Agricultural Outlook',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      AgriculturalAlertsSection(alerts: insights.alerts),
                      SizedBox(height: 24.h),
                      Text(
                        '7-Day Forecast',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      DailyForecastList(dailyForecasts: insights.dailyForecasts),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
