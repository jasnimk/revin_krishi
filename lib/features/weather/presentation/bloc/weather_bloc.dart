import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_result.dart';
import '../../data/repositories/weather_repository.dart';
import 'weather_event.dart';
import 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final WeatherRepository _repository;

  WeatherBloc(this._repository) : super(const WeatherInitial()) {
    on<LoadWeatherInsights>(_onLoadWeatherInsights);
  }

  Future<void> _onLoadWeatherInsights(
    LoadWeatherInsights event,
    Emitter<WeatherState> emit,
  ) async {
    emit(const WeatherLoading());

    final result = await _repository.getWeatherInsights();

    switch (result) {
      case Success(:final data):
        emit(WeatherLoaded(data));
      case Failure(:final message):
        emit(WeatherError(message));
    }
  }
}
