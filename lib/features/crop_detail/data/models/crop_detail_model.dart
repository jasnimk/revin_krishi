import 'package:json_annotation/json_annotation.dart';
import '../../../explorer/data/models/crop_model.dart';

part 'crop_detail_model.g.dart';

@JsonSerializable()
class CropDetailModel {
  final int id;

  @JsonKey(name: 'common_name')
  final String commonName;

  @JsonKey(name: 'scientific_name')
  final List<String>? scientificName;

  final String? type;
  final String? cycle;
  final String? watering;

  @JsonKey(name: 'watering_period')
  final String? wateringPeriod;

  @JsonKey(name: 'watering_general_benchmark')
  final WateringBenchmark? wateringBenchmark;

  @StringListConverter()
  final List<String>? sunlight;

  @JsonKey(name: 'pruning_month')
  @StringListConverter()
  final List<String>? pruningMonth;

  @JsonKey(name: 'maintenance')
  final String? maintenance;

  @JsonKey(name: 'growth_rate')
  final String? growthRate;

  @JsonKey(name: 'soil')
  @StringListConverter()
  final List<String>? soil;

  @JsonKey(name: 'flowers')
  final bool? flowers;

  @JsonKey(name: 'flowering_season')
  final String? floweringSeason;

  @JsonKey(name: 'harvest_season')
  final String? harvestSeason;

  @JsonKey(name: 'leaf')
  final bool? leaf;

  @JsonKey(name: 'fruits')
  final bool? fruits;

  @JsonKey(name: 'fruiting_season')
  final String? fruitingSeason;

  @JsonKey(name: 'edible_fruit')
  final bool? edibleFruit;

  @JsonKey(name: 'edible_leaf')
  final bool? edibleLeaf;

  @JsonKey(name: 'poisonous_to_humans')
  final int? poisonousToHumans;

  @JsonKey(name: 'poisonous_to_pets')
  final int? poisonousToPets;

  @JsonKey(name: 'tropical')
  final bool? tropical;

  @JsonKey(name: 'indoor')
  final bool? indoor;

  @JsonKey(name: 'care_level')
  final String? careLevel;

  @JsonKey(name: 'drought_tolerant')
  final bool? droughtTolerant;

  @JsonKey(name: 'salt_tolerant')
  final bool? saltTolerant;

  @JsonKey(name: 'thorny')
  final bool? thorny;

  @JsonKey(name: 'invasive')
  final bool? invasive;

  @JsonKey(name: 'pest_susceptibility')
  @StringListConverter()
  final List<String>? pestSusceptibility;

  @JsonKey(name: 'hardiness')
  final HardinessInfo? hardiness;

  @JsonKey(name: 'hardiness_location')
  final HardinessLocation? hardinessLocation;

  @JsonKey(name: 'dimension')
  final Dimension? dimension;

  @JsonKey(name: 'default_image')
  final ImageData? defaultImage;

  const CropDetailModel({
    required this.id,
    required this.commonName,
    this.scientificName,
    this.type,
    this.cycle,
    this.watering,
    this.wateringPeriod,
    this.wateringBenchmark,
    this.sunlight,
    this.pruningMonth,
    this.maintenance,
    this.growthRate,
    this.soil,
    this.flowers,
    this.floweringSeason,
    this.harvestSeason,
    this.leaf,
    this.fruits,
    this.fruitingSeason,
    this.edibleFruit,
    this.edibleLeaf,
    this.poisonousToHumans,
    this.poisonousToPets,
    this.tropical,
    this.indoor,
    this.careLevel,
    this.droughtTolerant,
    this.saltTolerant,
    this.thorny,
    this.invasive,
    this.pestSusceptibility,
    this.hardiness,
    this.hardinessLocation,
    this.dimension,
    this.defaultImage,
  });

  factory CropDetailModel.fromJson(Map<String, dynamic> json) =>
      _$CropDetailModelFromJson(json);

  Map<String, dynamic> toJson() => _$CropDetailModelToJson(this);

  String get displayName => commonName;

  String get healthStatus {
    // Calculate health based on care requirements and tolerance
    if (droughtTolerant == true && saltTolerant == true) {
      return 'Healthy';
    }
    if (invasive == true || (pestSusceptibility?.isNotEmpty ?? false)) {
      return 'Monitor';
    }
    return 'Healthy';
  }

  String get waterRequirement {
    if (watering == null) return 'Medium';
    final water = watering!.toLowerCase();
    if (water.contains('frequent') || water.contains('high')) {
      return 'High';
    } else if (water.contains('minimum') || water.contains('low')) {
      return 'Low';
    }
    return 'Medium';
  }

  String get soilType {
    if (soil == null || soil!.isEmpty) return 'Loamy';
    final soilText = soil!.first.toLowerCase();
    if (soilText.contains('clay')) return 'Clay';
    if (soilText.contains('sand')) return 'Sandy';
    if (soilText.contains('loam')) return 'Loamy';
    return 'Well-drained';
  }

  String get temperatureRange {
    if (hardiness?.min != null && hardiness?.max != null) {
      return '${hardiness!.min}°C-${hardiness!.max}°C';
    }
    // Default ranges based on cycle
    if (cycle?.toLowerCase() == 'annual') return '20-30°C';
    if (cycle?.toLowerCase() == 'perennial') return '15-35°C';
    return '20-30°C';
  }

  int get growthDays {
    // Calculate based on growth rate
    if (growthRate == null) return 45;
    final rate = growthRate!.toLowerCase();
    if (rate.contains('high') || rate.contains('fast')) return 30;
    if (rate.contains('low') || rate.contains('slow')) return 90;
    return 45;
  }
}

@JsonSerializable()
class WateringBenchmark {
  final String? value;
  final String? unit;

  const WateringBenchmark({
    this.value,
    this.unit,
  });

  factory WateringBenchmark.fromJson(Map<String, dynamic> json) =>
      _$WateringBenchmarkFromJson(json);

  Map<String, dynamic> toJson() => _$WateringBenchmarkToJson(this);

  int get daysInterval {
    if (value == null) return 5;
    try {
      // Extract number from "5-7" format
      final parts = value!.split('-');
      if (parts.isNotEmpty) {
        return int.tryParse(parts.first.trim()) ?? 5;
      }
    } catch (e) {
      return 5;
    }
    return 5;
  }
}

@JsonSerializable()
class HardinessInfo {
  final String? min;
  final String? max;

  const HardinessInfo({
    this.min,
    this.max,
  });

  factory HardinessInfo.fromJson(Map<String, dynamic> json) =>
      _$HardinessInfoFromJson(json);

  Map<String, dynamic> toJson() => _$HardinessInfoToJson(this);
}

@JsonSerializable()
class HardinessLocation {
  @JsonKey(name: 'full_url')
  final String? fullUrl;

  @JsonKey(name: 'full_iframe')
  final String? fullIframe;

  const HardinessLocation({
    this.fullUrl,
    this.fullIframe,
  });

  factory HardinessLocation.fromJson(Map<String, dynamic> json) =>
      _$HardinessLocationFromJson(json);

  Map<String, dynamic> toJson() => _$HardinessLocationToJson(this);
}

@JsonSerializable()
class Dimension {
  final String? type;

  @JsonKey(name: 'min_value')
  final double? minValue;

  @JsonKey(name: 'max_value')
  final double? maxValue;

  final String? unit;

  const Dimension({
    this.type,
    this.minValue,
    this.maxValue,
    this.unit,
  });

  factory Dimension.fromJson(Map<String, dynamic> json) =>
      _$DimensionFromJson(json);

  Map<String, dynamic> toJson() => _$DimensionToJson(this);
}

// Domain models for UI
class IrrigationSchedule {
  final DateTime nextSchedule;
  final String frequency;
  final String amount;

  const IrrigationSchedule({
    required this.nextSchedule,
    required this.frequency,
    required this.amount,
  });

  int get daysRemaining {
    final now = DateTime.now();
    final difference = nextSchedule.difference(now);
    return difference.inDays;
  }

  String get displayDays {
    final days = daysRemaining;
    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    return 'In $days Days';
  }
}

class FertilizerRecommendation {
  final String name;
  final String dosage;
  final String timing;
  final String notes;
  final bool isDueNow;

  const FertilizerRecommendation({
    required this.name,
    required this.dosage,
    required this.timing,
    required this.notes,
    this.isDueNow = false,
  });
}
