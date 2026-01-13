import 'package:dio/dio.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/config/env_config.dart';
import '../data_sources/crop_api_service.dart';
import '../models/crop_model.dart';

class CropExplorerRepository {
  final CropApiService _cropApiService;

  CropExplorerRepository(this._cropApiService);

  Future<ApiResult<List<CropModel>>> getCrops() async {
    try {

      final searchTerms = ['tomato', 'rice', 'wheat', 'corn', 'potato', 'onion'];
      final allCrops = <CropModel>[];

      for (final term in searchTerms) {
        try {
          final response = await _cropApiService.getPlantsList(
            EnvConfig.perenualApiKey,
            page: 1,
            query: term,
          );

          for (final crop in response.data) {
            try {
              allCrops.add(crop);
            } catch (e) {
              // Skip crops that fail to parse
            }
          }
        } catch (e) {
          // Continue with other search terms if one fails
        }
      }

      if (allCrops.isEmpty) {
        return Success(_getMockCrops());
      }

      final uniqueCrops = <int, CropModel>{};
      for (final crop in allCrops) {
        uniqueCrops[crop.id] = crop;
      }

      return Success(uniqueCrops.values.toList());
    } on DioException catch (e) {
      print('[CropExplorer] API error: ${e.message}');
      return Success(_getMockCrops());
    } catch (e) {
      print('[CropExplorer] Error: $e');
      return Success(_getMockCrops());
    }
  }

  List<CropModel> _getMockCrops() {
    return const [
      CropModel(
        id: 1,
        commonName: 'Rice',
        scientificName: ['Oryza sativa'],
        cycle: 'annual',
        watering: 'frequent',
        sunlight: ['full sun'],
        defaultImage: ImageData(
          mediumUrl: 'https://images.unsplash.com/photo-1536304447766-da0ed4ce1b73',
        ),
      ),
      CropModel(
        id: 2,
        commonName: 'Wheat',
        scientificName: ['Triticum aestivum'],
        cycle: 'biennial',
        watering: 'average',
        sunlight: ['full sun'],
        defaultImage: ImageData(
          mediumUrl: 'https://images.unsplash.com/photo-1574323427-f01c9a94db6d',
        ),
      ),
      CropModel(
        id: 3,
        commonName: 'Tomato',
        scientificName: ['Solanum lycopersicum'],
        cycle: 'perennial',
        watering: 'average',
        sunlight: ['full sun', 'part sun'],
        defaultImage: ImageData(
          mediumUrl: 'https://images.unsplash.com/photo-1592841200221-a6898f307baa',
        ),
      ),
      CropModel(
        id: 4,
        commonName: 'Chickpeas',
        scientificName: ['Cicer arietinum'],
        cycle: 'biennial',
        watering: 'minimum',
        sunlight: ['full sun'],
        defaultImage: ImageData(
          mediumUrl: 'https://images.unsplash.com/photo-1610779276674-c2e27bb2e37f',
        ),
      ),
      CropModel(
        id: 5,
        commonName: 'Maize',
        scientificName: ['Zea mays'],
        cycle: 'annual',
        watering: 'average',
        sunlight: ['full sun'],
        defaultImage: ImageData(
          mediumUrl: 'https://images.unsplash.com/photo-1603048955-6324580c51f0',
        ),
      ),
      CropModel(
        id: 6,
        commonName: 'Okra',
        scientificName: ['Abelmoschus esculentus'],
        cycle: 'perennial',
        watering: 'minimum',
        sunlight: ['full sun'],
        defaultImage: ImageData(
          mediumUrl: 'https://images.unsplash.com/photo-1623428187969-5da2dcea5ebf',
        ),
      ),
    ];
  }
}
