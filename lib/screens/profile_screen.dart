import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';
import 'history_screen.dart'; 

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return "Just now";
    DateTime date = timestamp.toDate();
    return "${date.month}/${date.day}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
  }

  String _cleanDuration(String input) {
    String numberOnly = input.replaceAll(RegExp(r'[^0-9]'), ''); 
    if (numberOnly.isEmpty) return "N/A";
    return "$numberOnly mins";
  }

  String _calculateStrongestCategory(int litPct, int phyPct, int cogPct, int totalAdded) {
    if (totalAdded == 0) return "Keep Exploring!";
    if (litPct > phyPct && litPct > cogPct) return "Literacy & Numeracy";
    if (phyPct > litPct && phyPct > cogPct) return "Physical Activities";
    if (cogPct > litPct && cogPct > phyPct) return "Cognitive Skills";
    return "Well Balanced";
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = FirebaseAuth.instance.currentUser?.email ?? "Parent";
    final displayName = userEmail.split('@')[0];
    final String uid = FirebaseAuth.instance.currentUser!.uid; 

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.orange,
        elevation: 0,
        title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        automaticallyImplyLeading: false, 
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 30, top: 20),
              decoration: const BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Text(displayName[0].toUpperCase(), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.orange)),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(displayName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 4),
                        Text(userEmail, style: const TextStyle(fontSize: 14, color: Colors.white70)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .collection('activities')
                    .orderBy('timestamp', descending: true) 
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Colors.orange));
                  }

                  var docs = snapshot.data?.docs ?? [];
                  int totalAdded = docs.length;
                  
                  // 👉 这就是你截图里缺少的积分逻辑！
                  var completedDocs = docs.where((doc) => (doc.data() as Map<String, dynamic>)['isCompleted'] == true).toList();
                  int completedCount = completedDocs.length;
                  int totalPoints = completedCount * 10; 
                  
                  int litCount = docs.where((doc) => doc['category'] == 'Literacy').length;
                  int phyCount = docs.where((doc) => doc['category'] == 'Physical').length;
                  int cogCount = docs.where((doc) => doc['category'] == 'Cognitive').length;

                  int litPct = totalAdded == 0 ? 0 : ((litCount / totalAdded) * 100).round();
                  int phyPct = totalAdded == 0 ? 0 : ((phyCount / totalAdded) * 100).round();
                  int cogPct = totalAdded == 0 ? 0 : ((cogCount / totalAdded) * 100).round();

                  String strongest = _calculateStrongestCategory(litPct, phyPct, cogPct, totalAdded);

                  bool badge1Unlocked = completedCount >= 1; 
                  bool badge2Unlocked = completedCount >= 5; 
                  bool litDone = completedDocs.any((d) => d['category'] == 'Literacy');
                  bool phyDone = completedDocs.any((d) => d['category'] == 'Physical');
                  bool cogDone = completedDocs.any((d) => d['category'] == 'Cognitive');
                  bool badge3Unlocked = (litDone && phyDone && cogDone); 

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Activity Analytics", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10, spreadRadius: 2)]),
                        child: Column(
                          children: [
                            const Icon(Icons.workspace_premium_rounded, size: 50, color: Colors.orangeAccent),
                            const SizedBox(height: 10),
                            
                            // 👉 你的 Profile 页面现在会有这行霸气的大字了！
                            Text("Total Points: $totalPoints", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.orange)),
                            Text("Completed: $completedCount / Added: $totalAdded", style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.bold)),
                            
                            const SizedBox(height: 15),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatItem("Literacy", "$litPct%", Colors.blue),
                                _buildStatItem("Physical", "$phyPct%", Colors.orange),
                                _buildStatItem("Cognitive", "$cogPct%", Colors.green),
                              ],
                            )
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Recent History", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          if (totalAdded > 0)
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const HistoryScreen()),
                                );
                              }, 
                              child: const Text("View All", style: TextStyle(color: Colors.orange))
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      
                      totalAdded == 0 
                        ? const Padding(
                            padding: EdgeInsets.all(20.0),
                            child: Center(child: Text("No activities yet. Add some in Home!", style: TextStyle(color: Colors.grey))),
                          )
                        : ListView.builder(
                            shrinkWrap: true, 
                            physics: const NeverScrollableScrollPhysics(), 
                            itemCount: docs.length > 3 ? 3 : docs.length,
                            itemBuilder: (context, index) {
                              var data = docs[index].data() as Map<String, dynamic>;
                              Timestamp? ts = data['timestamp'] as Timestamp?;
                              
                              Color color = data['category'] == 'Literacy' ? Colors.blue : data['category'] == 'Physical' ? Colors.orange : Colors.green;
                              IconData icon = data['category'] == 'Literacy' ? Icons.menu_book : data['category'] == 'Physical' ? Icons.directions_run : Icons.extension;
                              
                              bool isCompleted = data['isCompleted'] ?? false;

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12.0),
                                elevation: 1,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: isCompleted ? Colors.grey.shade200 : color.withOpacity(0.1), 
                                    child: Icon(icon, color: isCompleted ? Colors.grey : color)
                                  ),
                                  title: Text(
                                    data['title'], 
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      decoration: isCompleted ? TextDecoration.lineThrough : null, 
                                      color: isCompleted ? Colors.grey : Colors.black,
                                    )
                                  ),
                                  subtitle: Text(data['category'], style: TextStyle(color: isCompleted ? Colors.grey : color, fontSize: 12, fontWeight: FontWeight.bold)),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      isCompleted 
                                        ? const Text("+10 Pts", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange))
                                        : Text(_cleanDuration(data['duration']), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(_formatTimestamp(ts), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                      const SizedBox(height: 20),

                      const Text("Milestone Badges", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildDynamicBadge("First Step", Icons.star_rounded, Colors.amber, badge1Unlocked),
                          _buildDynamicBadge("Active Learner", Icons.local_fire_department_rounded, Colors.deepOrange, badge2Unlocked),
                          _buildDynamicBadge("All-Rounder", Icons.workspace_premium_rounded, Colors.blue, badge3Unlocked),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red[50], foregroundColor: Colors.red, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text("Log Out", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  onPressed: () => _logout(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildDynamicBadge(String name, IconData icon, Color activeColor, bool isUnlocked) {
    return Expanded(
      child: Container(
        height: 100,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: isUnlocked ? activeColor.withOpacity(0.1) : Colors.grey.shade100, 
          borderRadius: BorderRadius.circular(20), 
          border: Border.all(color: isUnlocked ? activeColor.withOpacity(0.3) : Colors.grey.shade300)
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUnlocked ? icon : Icons.lock_outline_rounded, 
              color: isUnlocked ? activeColor : Colors.grey.shade400, 
              size: 36
            ),
            const SizedBox(height: 8),
            Text(
              name, 
              textAlign: TextAlign.center, 
              style: TextStyle(
                fontSize: 11, 
                fontWeight: FontWeight.bold, 
                color: isUnlocked ? activeColor : Colors.grey.shade500
              )
            ),
          ],
        ),
      ),
    );
  }
}