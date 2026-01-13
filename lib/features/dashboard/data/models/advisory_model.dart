class AdvisoryModel {
  final String title;
  final String description;
  final AdvisorySeverity severity;

  const AdvisoryModel({
    required this.title,
    required this.description,
    required this.severity,
  });

  static AdvisoryModel generateFromWeather({
    required double temperature,
    required int humidity,
    required int rainChance,
  }) {
    if (temperature > 30 && rainChance < 30) {
      return const AdvisoryModel(
        title: 'Time to Irrigate',
        description:
            'Based on soil moisture and zero rain forecast for the next 48 hours, your Rice field requires watering today.',
        severity: AdvisorySeverity.urgent,
      );
    } else if (rainChance > 70) {
      return const AdvisoryModel(
        title: 'Heavy Rain Expected',
        description:
            'Prepare for heavy rainfall. Ensure proper drainage in your fields.',
        severity: AdvisorySeverity.info,
      );
    } else if (temperature < 15) {
      return const AdvisoryModel(
        title: 'Cold Weather Alert',
        description:
            'Low temperatures expected. Protect sensitive crops from cold stress.',
        severity: AdvisorySeverity.info,
      );
    } else if (humidity > 80) {
      return const AdvisoryModel(
        title: 'High Humidity',
        description:
            'Elevated humidity levels. Monitor for fungal diseases in crops.',
        severity: AdvisorySeverity.info,
      );
    }

    return const AdvisoryModel(
      title: 'Weather Conditions Normal',
      description:
          'Current weather conditions are favorable for crop growth. Continue regular monitoring.',
      severity: AdvisorySeverity.info,
    );
  }
}

enum AdvisorySeverity {
  info,
  urgent,
}
