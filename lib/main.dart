// lib/main.dart
import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'screens/login_screen.dart';

// main is no longer async
void main() {
  // We no longer need to initialize anything before running the app
  runApp(const EchoBreakerApp());
}

class EchoBreakerApp extends StatelessWidget {
  const EchoBreakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EchoBreaker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const LoginScreen(),
    );
  }
}