import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/dio_client.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../../features/dashboard/data/data_sources/weather_api_service.dart';
import '../../features/dashboard/data/repositories/dashboard_repository.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/explorer/data/data_sources/crop_api_service.dart';
import '../../features/explorer/data/repositories/crop_explorer_repository.dart';
import '../../features/explorer/presentation/bloc/crop_explorer_bloc.dart';
import '../../features/crop_detail/data/repositories/crop_detail_repository.dart';
import '../../features/crop_detail/presentation/bloc/crop_detail_bloc.dart';
import '../../features/weather/data/data_sources/forecast_api_service.dart';
import '../../features/weather/data/repositories/weather_repository.dart';
import '../../features/weather/presentation/bloc/weather_bloc.dart';
import '../../features/navigation/cubit/navigation_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  final dioClient = DioClient();
  final prefs = await SharedPreferences.getInstance();

  getIt.registerLazySingleton(() => dioClient);
  getIt.registerLazySingleton(() => LocationService());
  getIt.registerLazySingleton(() => StorageService(prefs));

  getIt.registerLazySingleton(
    () => WeatherApiService(
      getIt<DioClient>().dio,
      baseUrl: DioClient.baseUrl,
    ),
  );

  getIt.registerLazySingleton(
    () => CropApiService(
      getIt<DioClient>().dio,
      baseUrl: 'https://perenual.com/api',
    ),
  );

  getIt.registerLazySingleton(
    () => ForecastApiService(
      getIt<DioClient>().dio,
      baseUrl: DioClient.baseUrl,
    ),
  );

  getIt.registerLazySingleton(
    () => DashboardRepository(
      getIt<WeatherApiService>(),
      getIt<LocationService>(),
      getIt<CropApiService>(),
    ),
  );

  getIt.registerFactory(
    () => DashboardBloc(getIt<DashboardRepository>()),
  );

  getIt.registerLazySingleton(
    () => CropExplorerRepository(getIt<CropApiService>()),
  );

  getIt.registerFactory(
    () => CropExplorerBloc(getIt<CropExplorerRepository>()),
  );

  getIt.registerLazySingleton(
    () => CropDetailRepository(getIt<CropApiService>()),
  );

  getIt.registerFactory(
    () => CropDetailBloc(getIt<CropDetailRepository>()),
  );

  getIt.registerLazySingleton(
    () => WeatherRepository(
      getIt<WeatherApiService>(),
      getIt<ForecastApiService>(),
      getIt<LocationService>(),
    ),
  );

  getIt.registerFactory(
    () => WeatherBloc(getIt<WeatherRepository>()),
  );

  getIt.registerFactory(() => NavigationCubit());
}
