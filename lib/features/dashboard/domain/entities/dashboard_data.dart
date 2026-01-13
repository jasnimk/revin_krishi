import '../../../../core/services/location_service.dart';
import '../../data/models/weather_model.dart';
import '../../data/models/crop_summary_model.dart';
import '../../data/models/advisory_model.dart';
import '../../data/models/task_model.dart';

class DashboardData {
  final WeatherModel weather;
  final LocationData location;
  final List<CropSummaryModel> crops;
  final AdvisoryModel advisory;
  final List<TaskModel> tasks;

  const DashboardData({
    required this.weather,
    required this.location,
    required this.crops,
    required this.advisory,
    required this.tasks,
  });
}
