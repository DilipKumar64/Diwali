import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/diwali_ceremony_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Digital Diwali Ceremony',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.orange,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D1421),
        fontFamily: 'Sans Serif',
      ),
      home: const DiwaliCeremonyScreen(),
    );
  }
}
