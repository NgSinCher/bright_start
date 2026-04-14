import 'package:flutter/material.dart';
import 'quiz_screen.dart'; 

class TrackerScreen extends StatelessWidget {
  const TrackerScreen({super.key});

  // Mock data for the 30-Question Developmental Tracker
  final List<Map<String, dynamic>> _quizCategories = const [
    {
      "title": "Literacy & Numeracy",
      "subtitle": "10 Questions",
      "icon": Icons.numbers_rounded,
      "color": Colors.blueAccent,
      "description": "E.g., Can your child identify 3 colors? Can they count to 10?",
      "progress": 0.0, // 0 to 1.0
    },
    {
      "title": "Health & Well-being",
      "subtitle": "10 Questions",
      "icon": Icons.favorite_rounded,
      "color": Colors.redAccent,
      "description": "Questions about nutrition, sleep routines, and basic hygiene habits.",
      "progress": 0.0,
    },
    {
      "title": "Social Skills",
      "subtitle": "10 Questions",
      "icon": Icons.people_rounded,
      "color": Colors.green,
      "description": "E.g., Does your child share toys? Can they follow simple instructions?",
      "progress": 0.0,
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.orange,
        elevation: 0,
        title: const Text(
          'Developmental Tracker',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        // Removed back button so it looks like a main tab
        automaticallyImplyLeading: false, 
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Container(
            padding: const EdgeInsets.all(20.0),
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.orange,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Track Milestones 🏆',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  "Complete these 30 questions to unlock your weekly milestone badge!",
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              "Assessment Categories",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          
          const SizedBox(height: 10),

          // List of Quiz Categories
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: _quizCategories.length,
              itemBuilder: (context, index) {
                final category = _quizCategories[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: InkWell( // Makes the card tappable with a ripple effect
                    borderRadius: BorderRadius.circular(15),
                    onTap: () {
                      // 👉 跳转到答题页面，并把当前的类别名字传过去
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => QuizScreen(category: category['title']),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Icon
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: category['color'].withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(category['icon'], color: category['color'], size: 30),
                          ),
                          const SizedBox(width: 16),
                          
                          // Text Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category['title'],
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  category['subtitle'],
                                  style: TextStyle(color: category['color'], fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  category['description'],
                                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                ),
                                const SizedBox(height: 12),
                                // Progress Bar
                                LinearProgressIndicator(
                                  value: category['progress'],
                                  backgroundColor: Colors.grey[200],
                                  color: category['color'],
                                  minHeight: 6,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}