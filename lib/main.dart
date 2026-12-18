import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/app_theme.dart';
import 'providers/circle_provider.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Firebase بأمان عشان لو مفيش نت التطبيق يفتح أوفلاين عادي
  try {
    await Firebase.initializeApp();
  } catch (_) {}

  // تسجيل الكنترولر في ذاكرة GetX عشان أي شاشة تقدر توصله بـ Get.find()
  Get.put(CircleProvider());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Golden Saving Club',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const LoginScreen(),
    );
  }
}