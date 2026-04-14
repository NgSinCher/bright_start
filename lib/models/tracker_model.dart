class TrackerModel {
  final String recordId;
  final String userId;      
  final String category;    
  final int score;          
  final DateTime dateTaken; 

  TrackerModel({
    required this.recordId,
    required this.userId,
    required this.category,
    required this.score,
    required this.dateTaken,
  });

  factory TrackerModel.fromJson(Map<String, dynamic> json) {
    return TrackerModel(
      recordId: json['recordId'] ?? '',
      userId: json['userId'] ?? '',
      category: json['category'] ?? '',
      score: json['score'] ?? 0,
      // Convert Firebase Timestamp string back to Flutter DateTime
      dateTaken: json['dateTaken'] != null 
          ? DateTime.parse(json['dateTaken']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recordId': recordId,
      'userId': userId,
      'category': category,
      'score': score,
      // Convert DateTime to ISO string for safe Firebase storage
      'dateTaken': dateTaken.toIso8601String(), 
    };
  }
}