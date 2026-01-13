import 'package:dio/dio.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/config/env_config.dart';
import '../../../explorer/data/data_sources/crop_api_service.dart';
import '../models/crop_detail_model.dart';

class CropDetailRepository {
  final CropApiService _cropApiService;

  CropDetailRepository(this._cropApiService);

  Future<ApiResult<CropDetailModel>> getCropDetails(int cropId) async {
    try {
      final cropDetail = await _cropApiService.getSpeciesDetails(cropId, EnvConfig.perenualApiKey);
      return Success(cropDetail);
    } on DioException catch (e) {
      return Failure.fromDioException(e);
    } catch (e) {
      return const Failure(message: 'An unexpected error occurred');
    }
  }

  IrrigationSchedule getIrrigationSchedule(CropDetailModel crop) {
    // Calculate next irrigation based on watering benchmark
    final daysInterval = crop.wateringBenchmark?.daysInterval ?? 5;
    final nextSchedule = DateTime.now().add(Duration(days: 2)); // Mock: 2 days from now

    String frequency;
    if (daysInterval <= 2) {
      frequency = 'Daily';
    } else if (daysInterval <= 5) {
      frequency = 'Every $daysInterval days';
    } else {
      frequency = 'Weekly';
    }

    String amount;
    final waterReq = crop.waterRequirement.toLowerCase();
    if (waterReq.contains('high')) {
      amount = '2-3 liters/plant';
    } else if (waterReq.contains('low')) {
      amount = '0.5-1 liter/plant';
    } else {
      amount = '1-2 liters/plant';
    }

    return IrrigationSchedule(
      nextSchedule: nextSchedule,
      frequency: frequency,
      amount: amount,
    );
  }

  List<FertilizerRecommendation> getFertilizerRecommendations(CropDetailModel crop) {
    final recommendations = <FertilizerRecommendation>[];

    // Determine growth stage (mock: vegetative stage)
    final growthDays = crop.growthDays;
    final isVegetativeStage = growthDays < 60;

    if (isVegetativeStage) {
      // Nitrogen-rich fertilizer for vegetative growth
      recommendations.add(
        const FertilizerRecommendation(
          name: 'Urea (45% N)',
          dosage: '50kg/acre',
          timing: 'Due Now',
          notes: 'Apply 50kg/acre for Nitrogen boost during this vegetative phase.',
          isDueNow: true,
        ),
      );

      recommendations.add(
        const FertilizerRecommendation(
          name: 'DAP (18-46-0)',
          dosage: '30kg/acre',
          timing: 'In 15 days',
          notes: 'Phosphorus for root development.',
          isDueNow: false,
        ),
      );
    } else {
      // Flowering/fruiting stage - balanced NPK
      recommendations.add(
        const FertilizerRecommendation(
          name: 'NPK (19-19-19)',
          dosage: '40kg/acre',
          timing: 'Due Now',
          notes: 'Balanced fertilizer for flowering and fruiting stage.',
          isDueNow: true,
        ),
      );
    }

    // Add potassium if fruiting crop
    if (crop.fruits == true || crop.edibleFruit == true) {
      recommendations.add(
        const FertilizerRecommendation(
          name: 'Muriate of Potash (MOP)',
          dosage: '25kg/acre',
          timing: 'Before flowering',
          notes: 'Potassium improves fruit quality and size.',
          isDueNow: false,
        ),
      );
    }

    // Organic matter for soil health
    if (crop.soil?.any((s) => s.toLowerCase().contains('loam') || s.toLowerCase().contains('clay')) ?? false) {
      recommendations.add(
        const FertilizerRecommendation(
          name: 'Compost / FYM',
          dosage: '5-10 tons/acre',
          timing: 'Before planting',
          notes: 'Improves soil structure and water retention.',
          isDueNow: false,
        ),
      );
    }

    return recommendations;
  }

  String getAdvisoryNote(CropDetailModel crop) {
    final notes = <String>[];

    // Watering advice
    if (crop.droughtTolerant == true) {
      notes.add('This crop is drought-tolerant. Avoid overwatering.');
    } else if (crop.waterRequirement.toLowerCase().contains('high')) {
      notes.add('Ensure soil is moist before application to prevent root burn.');
    }

    // Pest warning
    if (crop.pestSusceptibility != null && crop.pestSusceptibility!.isNotEmpty) {
      notes.add('Watch for common pests: ${crop.pestSusceptibility!.take(2).join(", ")}.');
    }

    // Soil advice
    if (crop.soil != null && crop.soil!.isNotEmpty) {
      notes.add('Best grown in ${crop.soil!.first.toLowerCase()} soil.');
    }

    return notes.isNotEmpty ? notes.first : 'Ensure soil is moist before application to prevent root burn.';
  }
}
