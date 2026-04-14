import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return "Just now";
    DateTime date = timestamp.toDate();
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return "${months[date.month - 1]} ${date.day}, ${date.year}";
  }

  void _showCommentsModal(BuildContext context, String docId, int totalComments) {
    final TextEditingController commentController = TextEditingController();
    final FocusNode focusNode = FocusNode(); // 控制键盘自动弹起
    final String currentUid = FirebaseAuth.instance.currentUser!.uid;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30.0))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.75, 
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Comments", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.purple.shade50, borderRadius: BorderRadius.circular(20)),
                      child: const Row(
                        children: [
                          Icon(Icons.auto_awesome_mosaic_rounded, size: 14, color: Colors.purple),
                          SizedBox(width: 4),
                          Text("Newest", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.purple)),
                        ],
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 20),
                
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(radius: 20, backgroundColor: Colors.grey.shade200, child: const Icon(Icons.person, color: Colors.grey)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(25)),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: commentController,
                                focusNode: focusNode, // 👉 绑定焦点
                                decoration: const InputDecoration(
                                  hintText: "Write your comments here...",
                                  hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 6.0),
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.deepPurpleAccent,
                                child: IconButton(
                                  icon: const Icon(Icons.send_rounded, color: Colors.white, size: 14),
                                  onPressed: () {
                                    if (commentController.text.isNotEmpty) {
                                      AuthService().addComment(docId, commentController.text);
                                      commentController.clear(); 
                                      focusNode.unfocus(); // 发送后收起键盘
                                    }
                                  },
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 25),
                const Divider(height: 1, color: Colors.black12),
                const SizedBox(height: 20),

                Expanded(
                  child: StreamBuilder(
                    stream: FirebaseFirestore.instance.collection('community_activities').doc(docId).collection('comments').orderBy('timestamp', descending: true).snapshots(),
                    builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Colors.purple));
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("Be the first to comment!", style: TextStyle(color: Colors.grey)));

                      return ListView.builder(
                        itemCount: snapshot.data!.docs.length,
                        itemBuilder: (context, index) {
                          var commentDoc = snapshot.data!.docs[index];
                          var commentData = commentDoc.data() as Map<String, dynamic>;
                          String commentId = commentDoc.id;
                          String firstLetter = commentData['senderName'][0].toUpperCase();

                          List<dynamic> commentLikes = commentData['likes'] ?? [];
                          List<dynamic> commentDislikes = commentData['dislikes'] ?? [];
                          bool isLiked = commentLikes.contains(currentUid);
                          bool isDisliked = commentDislikes.contains(currentUid);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 24),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(radius: 18, backgroundColor: Colors.purple.shade100, child: Text(firstLetter, style: const TextStyle(color: Colors.purple, fontWeight: FontWeight.bold))),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Text(commentData['senderName'], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.black87)),
                                          const SizedBox(width: 10),
                                          Text(_formatDate(commentData['timestamp'] as Timestamp?), style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(commentData['text'], style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4)),
                                      const SizedBox(height: 12),
                                      
                                      // 👉 满分修复：把点击范围加宽，并且改成必定捕获点击的 GestureDetector
                                      Row(
                                        children: [
                                          // 1. 点赞按钮
                                          GestureDetector(
                                            behavior: HitTestBehavior.opaque, // 保证点到空白处也有反应
                                            onTap: () => AuthService().toggleCommentLike(docId, commentId, commentLikes),
                                            child: Padding(
                                              padding: const EdgeInsets.only(right: 16.0, top: 4.0, bottom: 4.0),
                                              child: Row(
                                                children: [
                                                  Icon(isLiked ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined, size: 16, color: isLiked ? Colors.purple : Colors.grey.shade600),
                                                  const SizedBox(width: 6),
                                                  Text("${commentLikes.length}", style: TextStyle(color: isLiked ? Colors.purple : Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                            ),
                                          ),
                                          
                                          // 2. 踩按钮
                                          GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () => AuthService().toggleCommentDislike(docId, commentId, commentDislikes),
                                            child: Padding(
                                              padding: const EdgeInsets.only(right: 16.0, top: 4.0, bottom: 4.0),
                                              child: Row(
                                                children: [
                                                  Icon(isDisliked ? Icons.thumb_down_alt_rounded : Icons.thumb_down_alt_outlined, size: 16, color: isDisliked ? Colors.redAccent : Colors.grey.shade600),
                                                  const SizedBox(width: 6),
                                                  Text("${commentDislikes.length}", style: TextStyle(color: isDisliked ? Colors.redAccent : Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                            ),
                                          ),
                                          
                                          // 3. 回复按钮 (强制呼出键盘)
                                          GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () {
                                              commentController.text = "@${commentData['senderName']} ";
                                              commentController.selection = TextSelection.fromPosition(TextPosition(offset: commentController.text.length));
                                              FocusScope.of(context).requestFocus(focusNode); // 强制呼叫键盘！
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.only(right: 16.0, top: 4.0, bottom: 4.0),
                                              child: Row(
                                                children: [
                                                  Icon(Icons.chat_bubble_outline_rounded, size: 15, color: Colors.grey.shade600),
                                                  const SizedBox(width: 6),
                                                  Text("Reply", style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                )
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final String currentUid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.purpleAccent,
        elevation: 0,
        title: const Text('Discover Ideas', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.purpleAccent,
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Community 🌍', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                SizedBox(height: 8),
                Text("Explore activities and read comments.", style: TextStyle(fontSize: 16, color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance.collection('community_activities').orderBy('likes', descending: true).snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Colors.purple));
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No community activities yet.\nBe the first to share!", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)));

                var docs = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var doc = docs[index];
                    var data = doc.data() as Map<String, dynamic>;
                    String docId = doc.id;
                    List<dynamic> likedBy = data['likedBy'] ?? [];
                    bool isLiked = likedBy.contains(currentUid); 

                    Color color = data['category'] == 'Literacy' ? Colors.blue : data['category'] == 'Physical' ? Colors.orange : Colors.green;
                    IconData icon = data['category'] == 'Literacy' ? Icons.menu_book : data['category'] == 'Physical' ? Icons.directions_run : Icons.extension;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16.0),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(radius: 12, backgroundColor: Colors.purple.shade100, child: const Icon(Icons.person, size: 14, color: Colors.purple)),
                                const SizedBox(width: 8),
                                Text("Shared by ${data['creatorName']}", style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const Divider(),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(backgroundColor: color.withOpacity(0.1), radius: 25, child: Icon(icon, color: color, size: 28)),
                              title: Text(data['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text("${data['category']} • ${data['duration']} • ${data['ageGroup']}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              ),
                              
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    onTap: () => _showCommentsModal(context, docId, 0),
                                    child: const Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.chat_bubble_rounded, color: Colors.purpleAccent, size: 24),
                                        SizedBox(height: 4),
                                        Text("Discuss", style: TextStyle(color: Colors.purpleAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  InkWell(
                                    onTap: () => AuthService().toggleLike(docId, likedBy),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: isLiked ? Colors.redAccent : Colors.grey, size: 24),
                                        const SizedBox(height: 4),
                                        Text("${data['likes']}", style: TextStyle(fontWeight: FontWeight.bold, color: isLiked ? Colors.redAccent : Colors.grey)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}