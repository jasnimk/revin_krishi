class CropSummaryModel {
  final String id;
  final String name;
  final String variety;
  final String growthStage;
  final int daysSincePlanting;
  final String healthStatus;
  final int harvestInDays;
  final String? imageUrl;

  const CropSummaryModel({
    required this.id,
    required this.name,
    required this.variety,
    required this.growthStage,
    required this.daysSincePlanting,
    required this.healthStatus,
    required this.harvestInDays,
    this.imageUrl,
  });

  static List<CropSummaryModel> getMockData() {
    return [
      const CropSummaryModel(
        id: '1',
        name: 'Rice',
        variety: 'Basmati',
        growthStage: 'Vegetative Stage',
        daysSincePlanting: 34,
        healthStatus: 'Excellent',
        harvestInDays: 45,
      ),
      const CropSummaryModel(
        id: '2',
        name: 'Tomato',
        variety: 'Hybrid',
        growthStage: 'Flowering Stage',
        daysSincePlanting: 28,
        healthStatus: 'Monitor',
        harvestInDays: 21,
      ),
    ];
  }
}
