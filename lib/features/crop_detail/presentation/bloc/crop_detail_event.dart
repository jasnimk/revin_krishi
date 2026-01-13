import 'package:equatable/equatable.dart';

abstract class CropDetailEvent extends Equatable {
  const CropDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadCropDetail extends CropDetailEvent {
  final int cropId;

  const LoadCropDetail(this.cropId);

  @override
  List<Object?> get props => [cropId];
}
