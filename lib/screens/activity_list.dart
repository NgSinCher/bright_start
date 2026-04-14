import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

class ActivityListScreen extends StatefulWidget {
  const ActivityListScreen({super.key});

  @override
  State<ActivityListScreen> createState() => _ActivityListScreenState();
}

class _ActivityListScreenState extends State<ActivityListScreen> {
  DateTime _selectedDate = DateTime.now(); 
  final List<String> _ageCategories = ["All Ages", "Babies (0-1)", "Toddlers (1-4)", "Childhood (5-9)", "Pre-Teens (10-13)"];
  String _selectedAge = "All Ages"; 

  void _showAddActivityModal() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController durationController = TextEditingController();
    String selectedCategory = 'Physical'; 
    String selectedAgeGroup = 'Toddlers (1-4)';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25.0))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Add Custom Activity", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(labelText: 'Activity Name', border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: durationController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: 'Duration (mins)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                      items: ['Physical', 'Cognitive', 'Literacy'].map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                      onChanged: (val) => setModalState(() => selectedCategory = val!),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedAgeGroup,
                      decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                      items: _ageCategories.where((age) => age != "All Ages").map((age) => DropdownMenuItem(value: age, child: Text(age))).toList(),
                      onChanged: (val) => setModalState(() => selectedAgeGroup = val!),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                        onPressed: () async {
                          if (titleController.text.isNotEmpty && durationController.text.isNotEmpty) {
                            await AuthService().addActivity(
                              title: titleController.text,
                              category: selectedCategory,
                              duration: "${durationController.text} mins",
                              ageGroup: selectedAgeGroup,
                              selectedDate: _selectedDate, 
                            );
                            if (context.mounted) Navigator.pop(context); 
                          }
                        },
                        child: const Text("Save Activity", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            }
          ),
        );
      },
    );
  }

  String _getWeekdayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String _cleanDuration(String input) {
    String numberOnly = input.replaceAll(RegExp(r'[^0-9]'), ''); 
    if (numberOnly.isEmpty) return "N/A";
    return "$numberOnly mins";
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = FirebaseAuth.instance.currentUser?.email ?? "Parent";
    final displayName = userEmail.split('@')[0];
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.orange,
        elevation: 0,
        title: const Text('Daily Activities', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        automaticallyImplyLeading: false, 
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 28),
            onPressed: _showAddActivityModal,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            width: double.infinity,
            decoration: const BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hello, $displayName! 👋', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 8),
                const Text("Your live activities from Cloud Firestore.", style: TextStyle(fontSize: 16, color: Colors.white70)),
              ],
            ),
          ),
          
          const SizedBox(height: 20),

          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: _ageCategories.length,
              itemBuilder: (context, index) {
                final age = _ageCategories[index];
                bool isSelected = _selectedAge == age;
                return GestureDetector(
                  onTap: () => setState(() => _selectedAge = age),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(color: isSelected ? Colors.orange : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: isSelected ? Colors.orange : Colors.grey.shade300)),
                    child: Center(child: Text(age, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal))),
                  ),
                );
              }
            )
          ),
          
          const SizedBox(height: 25),
          
          const Padding(padding: EdgeInsets.symmetric(horizontal: 20.0), child: Text("Schedule", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
          const SizedBox(height: 10),
          
          SizedBox(
            height: 85, 
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              scrollDirection: Axis.horizontal, 
              itemCount: 14, 
              itemBuilder: (context, index) {
                DateTime date = DateTime.now().subtract(const Duration(days: 1)).add(Duration(days: index));
                bool isSelected = date.day == _selectedDate.day && date.month == _selectedDate.month && date.year == _selectedDate.year;

                return GestureDetector(
                  onTap: () => setState(() => _selectedDate = date),
                  child: Container(
                    width: 65,
                    margin: const EdgeInsets.only(right: 12.0),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.orange : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? Colors.orange : Colors.grey.shade300),
                      boxShadow: isSelected ? [BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_getWeekdayName(date.weekday), style: TextStyle(color: isSelected ? Colors.white70 : Colors.grey, fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 5),
                        Text('${date.day}', style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0), 
            child: Text(
              _selectedDate.day == DateTime.now().day && _selectedDate.month == DateTime.now().month ? "Today's Plan" : "Plan for ${_getWeekdayName(_selectedDate.weekday)}, ${_selectedDate.day}", 
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)
            )
          ),
          const SizedBox(height: 10),

          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .collection('activities')
                  .orderBy('timestamp', descending: true) 
                  .snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.orange));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No activities found.\nTap '+' to add to Cloud Firestore!", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)));
                }

                var allDocs = snapshot.data!.docs;

                var docs = allDocs.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  Timestamp? ts = data['timestamp'] as Timestamp?;
                  if (ts == null) return false;
                  DateTime date = ts.toDate(); 
                  return date.year == _selectedDate.year && date.month == _selectedDate.month && date.day == _selectedDate.day;
                }).toList();

                if (_selectedAge != "All Ages") {
                  docs = docs.where((doc) => (doc.data() as Map<String, dynamic>)['ageGroup'] == _selectedAge).toList();
                }

                if (docs.isEmpty) {
                   return const Center(child: Text("No activities scheduled for this day.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var doc = docs[index]; 
                    var data = doc.data() as Map<String, dynamic>; 
                    String docId = doc.id; 
                    
                    Color color = data['category'] == 'Literacy' ? Colors.blue : data['category'] == 'Physical' ? Colors.orange : Colors.green;
                    IconData icon = data['category'] == 'Literacy' ? Icons.menu_book : data['category'] == 'Physical' ? Icons.directions_run : Icons.extension;
                    
                    bool isCompleted = data['isCompleted'] ?? false; 

                    return Dismissible(
                      key: Key(docId), 
                      direction: DismissDirection.endToStart, 
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 16.0), padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(15)),
                        alignment: Alignment.centerRight, child: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 30),
                      ),
                      onDismissed: (direction) async { await AuthService().deleteActivity(docId); },
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 16.0), 
                        elevation: isCompleted ? 0 : 2, 
                        color: isCompleted ? Colors.grey.shade50 : Colors.white, 
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0), 
                          
                          // 👉 这就是你截图里缺少的打勾按钮！
                          leading: Row(
                            mainAxisSize: MainAxisSize.min, // 确保它不溢出
                            children: [
                              InkWell(
                                onTap: () => AuthService().toggleActivityCompletion(docId, isCompleted),
                                child: Icon(
                                  isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                  color: isCompleted ? Colors.green : Colors.grey.shade400,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 8),
                              CircleAvatar(
                                backgroundColor: isCompleted ? Colors.grey.shade200 : color.withOpacity(0.1), 
                                radius: 20, 
                                child: Icon(icon, color: isCompleted ? Colors.grey : color, size: 20)
                              ),
                            ],
                          ),

                          title: Text(
                            data['title'], 
                            style: TextStyle(
                              fontWeight: FontWeight.bold, 
                              fontSize: 18, 
                              color: isCompleted ? Colors.grey : Colors.black, 
                              decoration: isCompleted ? TextDecoration.lineThrough : null 
                            )
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Row(
                              children: [
                                _buildTag(data['category'], isCompleted ? Colors.grey : color),
                                const SizedBox(width: 10),
                                Row(
                                  children: [
                                    Icon(Icons.timer_outlined, size: 16, color: Colors.grey.shade400),
                                    const SizedBox(width: 4),
                                    Text(_cleanDuration(data['duration']), style: TextStyle(color: Colors.grey.shade500)),
                                  ],
                                )
                              ],
                            ),
                          ),
                          
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min, 
                            children: [
                              IconButton(
                                icon: Icon(Icons.ios_share_rounded, color: isCompleted ? Colors.grey : Colors.purpleAccent),
                                tooltip: "Share to Community",
                                onPressed: () async {
                                  await AuthService().shareToCommunity(data);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Shared to Community! 🌍"), backgroundColor: Colors.purple, behavior: SnackBarBehavior.floating));
                                  }
                                },
                              ),
                              IconButton(
                                icon: Icon(Icons.delete_outline_rounded, color: isCompleted ? Colors.grey : Colors.redAccent),
                                tooltip: "Delete Activity",
                                onPressed: () async {
                                  await AuthService().deleteActivity(docId);
                                },
                              ),
                            ],
                          ),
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

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}