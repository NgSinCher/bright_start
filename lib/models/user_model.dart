class UserModel {
  final String uid;
  final String parentName;
  final String childName;
  final int childAge;
  final List<String> badges; // Stores the IDs of unlocked badges

  UserModel({
    required this.uid,
    required this.parentName,
    required this.childName,
    required this.childAge,
    required this.badges,
  });

  // Convert Firebase data (Map) into a UserModel object
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      parentName: json['parentName'] ?? '',
      childName: json['childName'] ?? '',
      childAge: json['childAge'] ?? 0,
      // Safely convert the dynamic list from Firebase to a List<String>
      badges: List<String>.from(json['badges'] ?? []), 
    );
  }

  // Convert UserModel object back to a Map to save in Firebase
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'parentName': parentName,
      'childName': childName,
      'childAge': childAge,
      'badges': badges,
    };
  }
}