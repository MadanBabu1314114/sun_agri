import 'package:flutter/material.dart';
import 'core/app.dart';

void main() {
  runApp(const SunAgriApp());
}

class SunAgriApp extends StatelessWidget {
  const SunAgriApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Agri AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const MainApp(),
    );
  }
}