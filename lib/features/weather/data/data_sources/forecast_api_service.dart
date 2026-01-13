import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/forecast_model.dart';

part 'forecast_api_service.g.dart';

@RestApi()
abstract class ForecastApiService {
  factory ForecastApiService(Dio dio, {String baseUrl}) = _ForecastApiService;

  @GET('/forecast')
  Future<ForecastResponse> getForecast(
    @Query('lat') double latitude,
    @Query('lon') double longitude,
    @Query('appid') String apiKey,
    @Query('units') String units,
  );
}
