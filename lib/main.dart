import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'constants/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


void main() {
  runApp(
      const ProviderScope(
      child: TabbeQAIApp(),
    ),
  );
}

class TabbeQAIApp extends StatelessWidget {
  const TabbeQAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TabbeQAI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}