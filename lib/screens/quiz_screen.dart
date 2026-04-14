import 'package:flutter/material.dart';

class QuizScreen extends StatefulWidget {
  final String category;

  // 这个页面需要接收一个参数：当前点击的是哪个类别的测试
  const QuizScreen({super.key, required this.category});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentQuestionIndex = 0;
  int _score = 0;

  // Mock Questions (这里我先放 3 题作为示范，后续你们可以扩展到 30 题)
  final List<Map<String, dynamic>> _questions = [
    {
      "question": "Can your child identify 3 primary colors?",
      "options": ["Yes, easily", "Sometimes", "Not yet"],
      "points": [2, 1, 0] // 不同的答案对应不同的分数
    },
    {
      "question": "Can they count from 1 to 10 without help?",
      "options": ["Yes, flawlessly", "With some help", "Cannot count yet"],
      "points": [2, 1, 0]
    },
    {
      "question": "Does your child share toys with others?",
      "options": ["Always shares", "Needs reminding", "Refuses to share"],
      "points": [2, 1, 0]
    }
  ];

  // 处理答题逻辑：加分并进入下一题
  void _answerQuestion(int points) {
    setState(() {
      _score += points;
      _currentQuestionIndex++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('${widget.category} Test'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      // 如果还没答完，显示题目；如果答完了，显示结果页
      body: _currentQuestionIndex < _questions.length
          ? _buildQuiz()
          : _buildResult(),
    );
  }

  // 题目与选项 UI
  Widget _buildQuiz() {
    final q = _questions[_currentQuestionIndex];
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 进度提示
          Text(
            "Question ${_currentQuestionIndex + 1} of ${_questions.length}",
            style: const TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          // 进度条
          LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / _questions.length,
            backgroundColor: Colors.orange[100],
            color: Colors.orange,
            minHeight: 8,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 40),
          // 题目内容
          Text(
            q['question'],
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 40),
          // 生成选项按钮
          ...List.generate(q['options'].length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(20),
                  backgroundColor: Colors.orange[50],
                  foregroundColor: Colors.orange[900],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 0,
                  side: BorderSide(color: Colors.orange.shade200),
                ),
                onPressed: () => _answerQuestion(q['points'][index]),
                child: Text(q['options'][index], style: const TextStyle(fontSize: 18)),
              ),
            );
          })
        ],
      ),
    );
  }

  // 👉 新增：计算入学准备度逻辑与结果展示
  Widget _buildResult() {
    // 计算总分百分比 (假设每题最高2分)
    int maxPossibleScore = _questions.length * 2;
    double percentage = (_score / maxPossibleScore) * 100;
    
    String readinessMessage = "";
    Color resultColor = Colors.green;

    // 根据百分比给出不同的诊断结果
    if (percentage >= 80) {
      readinessMessage = "Excellent! High readiness for Primary School.";
      resultColor = Colors.green;
    } else if (percentage >= 50) {
      readinessMessage = "On Track! Getting ready for Primary School.";
      resultColor = Colors.orange;
    } else {
      readinessMessage = "Keep Practicing! Build skills for Primary School.";
      resultColor = Colors.blue;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 根据结果变色的博士帽图标
            Icon(Icons.school_rounded, size: 100, color: resultColor),
            const SizedBox(height: 20),
            const Text("Assessment Complete!", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            // 显示百分比和诊断结果
            Text("Score: ${percentage.toStringAsFixed(0)}%", style: TextStyle(fontSize: 22, color: resultColor, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(readinessMessage, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, color: Colors.grey)),
            
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 10),
            
            const Text("New Badge Unlocked: ⭐ Readiness Star", style: TextStyle(fontSize: 16, color: Colors.orange, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () => Navigator.pop(context), 
                child: const Text("Return to Tracker", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}