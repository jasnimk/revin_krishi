import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/crop_model.dart';
import '../../../crop_detail/data/models/crop_detail_model.dart';

part 'crop_api_service.g.dart';

@RestApi(baseUrl: 'https://perenual.com/api')
abstract class CropApiService {
  factory CropApiService(Dio dio, {String baseUrl}) = _CropApiService;

  @GET('/species-list')
  Future<CropListResponse> getPlantsList(
    @Query('key') String apiKey, {
    @Query('page') int? page,
    @Query('q') String? query,
  });

  @GET('/species/details/{id}')
  Future<CropDetailModel> getSpeciesDetails(
    @Path('id') int id,
    @Query('key') String apiKey,
  );
}
