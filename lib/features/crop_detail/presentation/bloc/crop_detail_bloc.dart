import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_result.dart';
import '../../data/repositories/crop_detail_repository.dart';
import 'crop_detail_event.dart';
import 'crop_detail_state.dart';

class CropDetailBloc extends Bloc<CropDetailEvent, CropDetailState> {
  final CropDetailRepository _repository;

  CropDetailBloc(this._repository) : super(const CropDetailInitial()) {
    on<LoadCropDetail>(_onLoadCropDetail);
  }

  Future<void> _onLoadCropDetail(
    LoadCropDetail event,
    Emitter<CropDetailState> emit,
  ) async {
    emit(const CropDetailLoading());

    final result = await _repository.getCropDetails(event.cropId);

    switch (result) {
      case Success(:final data):
        final irrigationSchedule = _repository.getIrrigationSchedule(data);
        final fertilizerRecommendations = _repository.getFertilizerRecommendations(data);
        final advisoryNote = _repository.getAdvisoryNote(data);

        emit(CropDetailLoaded(
          crop: data,
          irrigationSchedule: irrigationSchedule,
          fertilizerRecommendations: fertilizerRecommendations,
          advisoryNote: advisoryNote,
        ));
      case Failure(:final message):
        emit(CropDetailError(message));
    }
  }
}
