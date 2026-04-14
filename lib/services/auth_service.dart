import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> signUpUser({required String email, required String password, required String parentName, required String childName, required int childAge}) async {
    String res = "Some error occurred";
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      UserModel userModel = UserModel(uid: credential.user!.uid, parentName: parentName, childName: childName, childAge: childAge, badges: []);
      await _firestore.collection('users').doc(credential.user!.uid).set(userModel.toJson());
      res = "success";
    } catch (e) { res = e.toString(); }
    return res;
  }

  Future<String> loginUser({required String email, required String password}) async {
    String res = "Some error occurred";
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      res = "success";
    } catch (e) { res = e.toString(); }
    return res;
  }

  // 👉 核心升级：增加 selectedDate 参数，强制活动保存在你点选的那一天
  Future<String> addActivity({
    required String title,
    required String category,
    required String duration,
    required String ageGroup,
    required DateTime selectedDate, // 👈 必须传这个日子过来
  }) async {
    String res = "Some error occurred";
    try {
      String uid = _auth.currentUser!.uid;
      
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('activities')
          .add({
        'title': title,
        'category': category,
        'duration': duration,
        'ageGroup': ageGroup,
        'isCompleted': false, 
        'points': 10,         
        // 👉 把日历上的日子，转换成 Firebase 能看懂的时间戳
        'timestamp': Timestamp.fromDate(selectedDate), 
      });
      res = "success";
      print("✅ Firestore upload success for date: $selectedDate"); 
    } catch (err) {
      res = err.toString();
      print("❌ Firestore Error: $err"); 
    }
    return res;
  }

  // 打勾/取消打勾的方法
  Future<void> toggleActivityCompletion(String docId, bool currentStatus) async {
    try {
      String uid = _auth.currentUser!.uid;
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('activities')
          .doc(docId)
          .update({
        'isCompleted': !currentStatus, 
      });
    } catch (e) { print("Error toggling completion: $e"); }
  }

  Future<void> deleteActivity(String docId) async {
    try {
      String uid = _auth.currentUser!.uid; 
      await _firestore.collection('users').doc(uid).collection('activities').doc(docId).delete();
    } catch (err) { print("Firestore Delete Error: $err"); }
  }

  Future<void> shareToCommunity(Map<String, dynamic> activityData) async {
    try {
      String uid = _auth.currentUser!.uid;
      String creatorName = _auth.currentUser!.email?.split('@')[0] ?? "Parent";
      await _firestore.collection('community_activities').add({
        'title': activityData['title'], 'category': activityData['category'], 'duration': activityData['duration'], 'ageGroup': activityData['ageGroup'],
        'creatorId': uid, 'creatorName': creatorName, 'likes': 0, 'likedBy': [], 'sharedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {}
  }

  Future<void> toggleLike(String docId, List<dynamic> currentLikedBy) async {
    try {
      String uid = _auth.currentUser!.uid;
      DocumentReference docRef = _firestore.collection('community_activities').doc(docId);
      if (currentLikedBy.contains(uid)) {
        await docRef.update({'likedBy': FieldValue.arrayRemove([uid]), 'likes': FieldValue.increment(-1)});
      } else {
        await docRef.update({'likedBy': FieldValue.arrayUnion([uid]), 'likes': FieldValue.increment(1)});
      }
    } catch (e) {}
  }

  Future<void> addComment(String docId, String text) async {
    try {
      String uid = _auth.currentUser!.uid;
      String senderName = _auth.currentUser!.email?.split('@')[0] ?? "Parent";
      await _firestore.collection('community_activities').doc(docId).collection('comments').add({
        'uid': uid, 'senderName': senderName, 'text': text, 'likes': [], 'dislikes': [], 'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {}
  }

  Future<void> toggleCommentLike(String activityId, String commentId, List<dynamic> currentLikes) async {
    try {
      String uid = _auth.currentUser!.uid;
      DocumentReference docRef = _firestore.collection('community_activities').doc(activityId).collection('comments').doc(commentId);
      if (currentLikes.contains(uid)) {
        await docRef.update({'likes': FieldValue.arrayRemove([uid])});
      } else {
        await docRef.update({'likes': FieldValue.arrayUnion([uid]), 'dislikes': FieldValue.arrayRemove([uid])});
      }
    } catch (e) {}
  }

  Future<void> toggleCommentDislike(String activityId, String commentId, List<dynamic> currentDislikes) async {
    try {
      String uid = _auth.currentUser!.uid;
      DocumentReference docRef = _firestore.collection('community_activities').doc(activityId).collection('comments').doc(commentId);
      if (currentDislikes.contains(uid)) {
        await docRef.update({'dislikes': FieldValue.arrayRemove([uid])});
      } else {
        await docRef.update({'dislikes': FieldValue.arrayUnion([uid]), 'likes': FieldValue.arrayRemove([uid])});
      }
    } catch (e) {}
  }
}