import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'login.dart';
import 'package:firebase_core/firebase_core.dart';
import 'bindings/app_binding.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Shop',
      initialBinding: AppBinding(),
      home: const LoginPage(),
    );
  }
}
