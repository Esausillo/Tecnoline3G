import 'package:flutter/material.dart';
import 'core/tema.dart';
import 'screens/splash_screen.dart';

void main() => runApp(const TecnolineApp());

class TecnolineApp extends StatelessWidget {
  const TecnolineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tecnoline 3G',
      theme: temaApp(),
      home: const SplashScreen(),
    );
  }
}