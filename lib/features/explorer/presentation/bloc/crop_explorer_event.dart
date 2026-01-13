import 'package:equatable/equatable.dart';
import '../../data/models/crop_model.dart';

abstract class CropExplorerEvent extends Equatable {
  const CropExplorerEvent();

  @override
  List<Object?> get props => [];
}

class LoadCrops extends CropExplorerEvent {
  const LoadCrops();
}

class SearchCrops extends CropExplorerEvent {
  final String query;

  const SearchCrops(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterCrops extends CropExplorerEvent {
  final CropCategory category;

  const FilterCrops(this.category);

  @override
  List<Object?> get props => [category];
}
