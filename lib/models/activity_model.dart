class ActivityModel {
  final String activityId;
  final String title;
  final String description;
  final String category; // e.g., "Literacy", "Health", "Social"
  final int targetAge;   // e.g., 3 (for 3 years old)
  final int durationMins; // Always around 5 minutes

  ActivityModel({
    required this.activityId,
    required this.title,
    required this.description,
    required this.category,
    required this.targetAge,
    required this.durationMins,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      activityId: json['activityId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'General',
      targetAge: json['targetAge'] ?? 0,
      durationMins: json['durationMins'] ?? 5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'activityId': activityId,
      'title': title,
      'description': description,
      'category': category,
      'targetAge': targetAge,
      'durationMins': durationMins,
    };
  }
}