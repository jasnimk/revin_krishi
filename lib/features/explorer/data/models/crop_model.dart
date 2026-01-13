import 'package:json_annotation/json_annotation.dart';

part 'crop_model.g.dart';

class StringListConverter implements JsonConverter<List<String>?, dynamic> {
  const StringListConverter();

  @override
  List<String>? fromJson(dynamic json) {
    if (json == null) return null;
    if (json is List) {
      return json.map((e) => e.toString()).toList();
    }
    if (json is String) {
      return [json];
    }
    return null;
  }

  @override
  dynamic toJson(List<String>? object) => object;
}

@JsonSerializable()
class CropModel {
  final int id;

  @JsonKey(name: 'common_name')
  final String commonName;

  @JsonKey(name: 'scientific_name')
  @StringListConverter()
  final List<String>? scientificName;

  @JsonKey(name: 'other_name')
  @StringListConverter()
  final List<String>? otherName;

  final String? cycle;
  final String? watering;

  @StringListConverter()
  final List<String>? sunlight;

  @JsonKey(name: 'default_image')
  final ImageData? defaultImage;

  const CropModel({
    required this.id,
    required this.commonName,
    this.scientificName,
    this.otherName,
    this.cycle,
    this.watering,
    this.sunlight,
    this.defaultImage,
  });

  factory CropModel.fromJson(Map<String, dynamic> json) =>
      _$CropModelFromJson(json);

  Map<String, dynamic> toJson() => _$CropModelToJson(this);

  String get displayName => commonName;

  String get season {
    if (cycle == null) return 'ALL SEASON';
    switch (cycle!.toLowerCase()) {
      case 'annual':
        return 'KHARIF SEASON';
      case 'perennial':
        return 'ALL SEASON';
      case 'biennial':
        return 'RABI SEASON';
      default:
        return 'ALL SEASON';
    }
  }

  String get waterRequirement {
    if (watering == null) return 'MEDIUM';
    final water = watering!.toLowerCase();
    if (water.contains('frequent') || water.contains('high')) {
      return 'HIGH';
    } else if (water.contains('minimum') || water.contains('low')) {
      return 'LOW';
    }
    return 'MEDIUM';
  }

  CropCategory get category {
    final name = commonName.toLowerCase();
    if (name.contains('rice') || name.contains('wheat') ||
        name.contains('maize') || name.contains('corn')) {
      return CropCategory.cereals;
    } else if (name.contains('tomato') || name.contains('okra') ||
               name.contains('potato') || name.contains('onion')) {
      return CropCategory.vegetables;
    } else if (name.contains('mango') || name.contains('apple') ||
               name.contains('banana') || name.contains('orange')) {
      return CropCategory.fruits;
    }
    return CropCategory.vegetables;
  }
}

@JsonSerializable()
class ImageData {
  @JsonKey(name: 'regular_url')
  final String? regularUrl;

  @JsonKey(name: 'medium_url')
  final String? mediumUrl;

  @JsonKey(name: 'small_url')
  final String? smallUrl;

  @JsonKey(name: 'thumbnail')
  final String? thumbnail;

  const ImageData({
    this.regularUrl,
    this.mediumUrl,
    this.smallUrl,
    this.thumbnail,
  });

  factory ImageData.fromJson(Map<String, dynamic> json) =>
      _$ImageDataFromJson(json);

  Map<String, dynamic> toJson() => _$ImageDataToJson(this);

  String? get imageUrl => mediumUrl ?? regularUrl ?? smallUrl ?? thumbnail;
}

enum CropCategory {
  all,
  cereals,
  vegetables,
  fruits;

  String get displayName {
    switch (this) {
      case CropCategory.all:
        return 'All';
      case CropCategory.cereals:
        return 'Cereals';
      case CropCategory.vegetables:
        return 'Vegetables';
      case CropCategory.fruits:
        return 'Fruits';
    }
  }
}

@JsonSerializable()
class CropListResponse {
  final List<CropModel> data;
  final int? to;
  final int? total;

  @JsonKey(name: 'current_page')
  final int? currentPage;

  const CropListResponse({
    required this.data,
    this.to,
    this.total,
    this.currentPage,
  });

  factory CropListResponse.fromJson(Map<String, dynamic> json) =>
      _$CropListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CropListResponseToJson(this);
}
