class TaskModel {
  final String id;
  final String title;
  final String description;
  final String dueTime;
  final String iconCode;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dueTime,
    required this.iconCode,
  });

  static List<TaskModel> getMockData() {
    return [
      const TaskModel(
        id: '1',
        title: 'Pest Inspection',
        description: 'Tomato plot',
        dueTime: 'Tomorrow morning',
        iconCode: 'bug_report',
      ),
      const TaskModel(
        id: '2',
        title: 'Fertilizer Top-dress',
        description: 'Rice field',
        dueTime: 'Oct 28',
        iconCode: 'grass',
      ),
      const TaskModel(
        id: '3',
        title: 'Soil Testing',
        description: 'North field section',
        dueTime: 'Oct 30',
        iconCode: 'science',
      ),
      const TaskModel(
        id: '4',
        title: 'Pruning',
        description: 'Tomato plants',
        dueTime: 'Nov 2',
        iconCode: 'content_cut',
      ),
    ];
  }
}
