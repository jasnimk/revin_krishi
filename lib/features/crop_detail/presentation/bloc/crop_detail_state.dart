import 'package:equatable/equatable.dart';
import '../../data/models/crop_detail_model.dart';

abstract class CropDetailState extends Equatable {
  const CropDetailState();

  @override
  List<Object?> get props => [];
}

class CropDetailInitial extends CropDetailState {
  const CropDetailInitial();
}

class CropDetailLoading extends CropDetailState {
  const CropDetailLoading();
}

class CropDetailLoaded extends CropDetailState {
  final CropDetailModel crop;
  final IrrigationSchedule irrigationSchedule;
  final List<FertilizerRecommendation> fertilizerRecommendations;
  final String advisoryNote;

  const CropDetailLoaded({
    required this.crop,
    required this.irrigationSchedule,
    required this.fertilizerRecommendations,
    required this.advisoryNote,
  });

  @override
  List<Object?> get props => [
        crop,
        irrigationSchedule,
        fertilizerRecommendations,
        advisoryNote,
      ];
}

class CropDetailError extends CropDetailState {
  final String message;

  const CropDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
