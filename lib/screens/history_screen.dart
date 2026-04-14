import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.orange,
        elevation: 0,
        title: const Text('Full History', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        // 设置白色的返回箭头
        iconTheme: const IconThemeData(color: Colors.white), 
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('activities')
            .orderBy('timestamp', descending: true) // 最新的排在最上面
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.orange));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No history found.", style: TextStyle(color: Colors.grey)));
          }

          var docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: docs.length, // 👉 这里没有限制，直接显示全部！
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              Timestamp? ts = data['timestamp'] as Timestamp?;

              Color color = data['category'] == 'Literacy' ? Colors.blue : data['category'] == 'Physical' ? Colors.orange : Colors.green;
              IconData icon = data['category'] == 'Literacy' ? Icons.menu_book : data['category'] == 'Physical' ? Icons.directions_run : Icons.extension;

              return Card(
                margin: const EdgeInsets.only(bottom: 12.0),
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
                  title: Text(data['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(data['category'], style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(_cleanDuration(data['duration']), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(_formatTimestamp(ts), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}