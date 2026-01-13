import 'package:dio/dio.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/config/env_config.dart';
import '../data_sources/weather_api_service.dart';
import '../models/weather_model.dart';
import '../models/crop_summary_model.dart';
import '../models/advisory_model.dart';
import '../models/task_model.dart';
import '../../domain/entities/dashboard_data.dart';
import '../../../explorer/data/data_sources/crop_api_service.dart';
import '../../../explorer/data/models/crop_model.dart';

class DashboardRepository {
  final WeatherApiService _weatherApiService;
  final LocationService _locationService;
  final CropApiService _cropApiService;

  DashboardRepository(
    this._weatherApiService,
    this._locationService,
    this._cropApiService,
  );

  Future<ApiResult<DashboardData>> getDashboardData() async {
    try {
      print('[Dashboard] Getting location...');
      final locationData = await _locationService.getCurrentLocation().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          print('[Dashboard] Location timeout, using fallback');
          return const LocationData(
            latitude: 10.7867,
            longitude: 76.6548,
            city: 'Palakkad',
            state: 'Kerala',
          );
        },
      );
      print('[Dashboard] Location: ${locationData.city}, ${locationData.state}');

      print('[Dashboard] Fetching weather...');
      final weatherResult = await _fetchWeather(
        locationData.latitude,
        locationData.longitude,
      );

      if (weatherResult is Failure) {
        final failure = weatherResult as Failure<WeatherModel>;
        print('[Dashboard] Weather fetch failed: ${failure.message}');
        return Failure(message: failure.message);
      }

      print('[Dashboard] Weather fetched successfully');
      final weatherModel = (weatherResult as Success<WeatherModel>).data;

      print('[Dashboard] Fetching random crops from API...');
      final crops = await _fetchRandomCrops();
      final tasks = TaskModel.getMockData();

      final int rainChance = _calculateRainChance(weatherModel);
      final advisory = AdvisoryModel.generateFromWeather(
        temperature: weatherModel.main.temperature,
        humidity: weatherModel.main.humidity,
        rainChance: rainChance,
      );

      final dashboardData = DashboardData(
        weather: weatherModel,
        location: locationData,
        crops: crops,
        advisory: advisory,
        tasks: tasks,
      );

      print('[Dashboard] Dashboard data loaded successfully');
      return Success(dashboardData);
    } catch (e, stackTrace) {
      print('[Dashboard] Error: $e');
      print('[Dashboard] Stack: $stackTrace');
      return Failure(message: 'Failed to load dashboard data: ${e.toString()}');
    }
  }

  Future<ApiResult<WeatherModel>> _fetchWeather(
    double latitude,
    double longitude,
  ) async {
    try {
      final weather = await _weatherApiService.getCurrentWeather(
        latitude,
        longitude,
        EnvConfig.openWeatherApiKey,
        'metric',
      );
      return Success(weather);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        print('[Dashboard] API key not yet activated, using mock weather data');
        return Success(_getMockWeatherData());
      }
      return Failure.fromDioException(e);
    } catch (e) {
      return Failure(message: 'Failed to fetch weather: ${e.toString()}');
    }
  }

  WeatherModel _getMockWeatherData() {
    return const WeatherModel(
      main: MainWeather(
        temperature: 28.0,
        humidity: 65,
      ),
      weather: [
        WeatherCondition(
          condition: 'Partly Sunny',
          icon: '02d',
        ),
      ],
    );
  }

  int _calculateRainChance(WeatherModel weather) {
    final condition = weather.weather.first.condition.toLowerCase();
    if (condition.contains('rain')) return 80;
    if (condition.contains('drizzle')) return 60;
    if (condition.contains('cloud')) return 30;
    return 20;
  }

  Future<List<CropSummaryModel>> _fetchRandomCrops() async {
    try {
      // Fetch a few random agricultural crops
      final searchTerms = ['rice', 'tomato', 'wheat'];
      final cropList = <CropSummaryModel>[];

      for (int i = 0; i < searchTerms.length && i < 3; i++) {
        try {
          final response = await _cropApiService.getPlantsList(
            EnvConfig.perenualApiKey,
            page: 1,
            query: searchTerms[i],
          );

          if (response.data.isNotEmpty) {
            final crop = response.data.first;

            // Convert CropModel to CropSummaryModel
            cropList.add(CropSummaryModel(
              id: crop.id.toString(),
              name: crop.commonName,
              variety: crop.scientificName?.firstOrNull ?? 'Unknown',
              growthStage: _getRandomGrowthStage(),
              daysSincePlanting: 20 + (i * 15),
              healthStatus: i == 0 ? 'Excellent' : 'Monitor',
              harvestInDays: 30 + (i * 10),
              imageUrl: crop.defaultImage?.imageUrl,
            ));
          }
        } catch (e) {
          print('[Dashboard] Failed to fetch crop ${searchTerms[i]}: $e');
        }
      }

      if (cropList.isEmpty) {
        print('[Dashboard] No crops fetched, using fallback');
        return CropSummaryModel.getMockData();
      }

      print('[Dashboard] Fetched ${cropList.length} crops from API');
      return cropList;
    } catch (e) {
      print('[Dashboard] Error fetching crops: $e');
      return CropSummaryModel.getMockData();
    }
  }

  String _getRandomGrowthStage() {
    final stages = [
      'Vegetative Stage',
      'Flowering Stage',
      'Fruiting Stage',
      'Germination Stage',
    ];
    return stages[DateTime.now().millisecond % stages.length];
  }
}
