import 'package:flutter/material.dart';
import 'features/home.dart';

void main() {
  runApp(const WanderCrewApp());
}

class WanderCrewApp extends StatelessWidget {
  const WanderCrewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WanderCrew',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.brown,
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'SF Pro',
      ),
      home: const HomePage(),
    );
  }
}