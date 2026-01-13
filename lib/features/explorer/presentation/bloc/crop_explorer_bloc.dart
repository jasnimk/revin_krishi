import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_result.dart';
import '../../data/models/crop_model.dart';
import '../../data/repositories/crop_explorer_repository.dart';
import 'crop_explorer_event.dart';
import 'crop_explorer_state.dart';

class CropExplorerBloc extends Bloc<CropExplorerEvent, CropExplorerState> {
  final CropExplorerRepository _repository;

  CropExplorerBloc(this._repository) : super(const CropExplorerLoading()) {
    on<LoadCrops>(_onLoadCrops);
    on<SearchCrops>(_onSearchCrops);
    on<FilterCrops>(_onFilterCrops);
  }

  Future<void> _onLoadCrops(
    LoadCrops event,
    Emitter<CropExplorerState> emit,
  ) async {
    emit(const CropExplorerLoading());

    final result = await _repository.getCrops();

    switch (result) {
      case Success(:final data):
        if (data.isEmpty) {
          emit(const CropExplorerEmpty());
        } else {
          emit(CropExplorerLoaded(
            allCrops: data,
            filteredCrops: data,
          ));
        }
      case Failure(:final message):
        emit(CropExplorerError(message));
    }
  }

  void _onSearchCrops(
    SearchCrops event,
    Emitter<CropExplorerState> emit,
  ) {
    final currentState = state;
    if (currentState is! CropExplorerLoaded) return;

    final query = event.query.toLowerCase();
    final filtered = _applyFilters(
      currentState.allCrops,
      query,
      currentState.selectedCategory,
    );

    if (filtered.isEmpty && query.isNotEmpty) {
      emit(const CropExplorerEmpty());
    } else {
      emit(currentState.copyWith(
        filteredCrops: filtered,
        searchQuery: query,
      ));
    }
  }

  void _onFilterCrops(
    FilterCrops event,
    Emitter<CropExplorerState> emit,
  ) {
    final currentState = state;
    if (currentState is! CropExplorerLoaded) return;

    final filtered = _applyFilters(
      currentState.allCrops,
      currentState.searchQuery,
      event.category,
    );

    if (filtered.isEmpty) {
      emit(const CropExplorerEmpty());
    } else {
      emit(currentState.copyWith(
        filteredCrops: filtered,
        selectedCategory: event.category,
      ));
    }
  }

  List<CropModel> _applyFilters(
    List<CropModel> crops,
    String query,
    CropCategory category,
  ) {
    var filtered = crops;

    if (category != CropCategory.all) {
      filtered = filtered.where((crop) => crop.category == category).toList();
    }

    if (query.isNotEmpty) {
      filtered = filtered.where((crop) {
        return crop.commonName.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }
}
