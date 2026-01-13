import 'package:equatable/equatable.dart';
import '../../data/models/crop_model.dart';

abstract class CropExplorerState extends Equatable {
  const CropExplorerState();

  @override
  List<Object?> get props => [];
}

class CropExplorerLoading extends CropExplorerState {
  const CropExplorerLoading();
}

class CropExplorerLoaded extends CropExplorerState {
  final List<CropModel> allCrops;
  final List<CropModel> filteredCrops;
  final CropCategory selectedCategory;
  final String searchQuery;

  const CropExplorerLoaded({
    required this.allCrops,
    required this.filteredCrops,
    this.selectedCategory = CropCategory.all,
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [allCrops, filteredCrops, selectedCategory, searchQuery];

  CropExplorerLoaded copyWith({
    List<CropModel>? allCrops,
    List<CropModel>? filteredCrops,
    CropCategory? selectedCategory,
    String? searchQuery,
  }) {
    return CropExplorerLoaded(
      allCrops: allCrops ?? this.allCrops,
      filteredCrops: filteredCrops ?? this.filteredCrops,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class CropExplorerEmpty extends CropExplorerState {
  const CropExplorerEmpty();
}

class CropExplorerError extends CropExplorerState {
  final String message;

  const CropExplorerError(this.message);

  @override
  List<Object?> get props => [message];
}
