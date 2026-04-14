import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'firebase_options.dart'; 
// Import the screens
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';

// Using async here because Firebase initialization is an asynchronous operation
void main() async {
  // Essential: Ensure the Flutter engine is initialized before interacting with Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize the Firebase connection
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Run the application
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BrightStart',
      // Hide the debug banner from the top right corner for a cleaner UI
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        // Changed to orange to match the warm theme of the app
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      // 👉 满分升级：自动判断跳转 (Auth Gate)
      home: StreamBuilder<User?>(
        // 实时监听 Firebase 的登录状态流
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 1. 如果还在连接确认中，显示一个橘色的加载圈圈
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator(color: Colors.orange)),
            );
          }
          
          // 2. 如果 snapshot 里面有数据，说明用户之前登录过且没退出
          if (snapshot.hasData) {
            return const MainScreen(); // 直接进入总控台
          }
          
          // 3. 如果没数据（没登录过，或者刚刚点击了 Log Out）
          return const LoginScreen(); // 回到登录页
        },
      ), 
    );
  }
}