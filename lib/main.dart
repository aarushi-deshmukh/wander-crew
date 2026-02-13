import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'constants/routes.dart';
import 'features/main_tabs.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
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

      // ✅ App Routes
      routes: {
        AppRoutes.mainTabs: (context) => const MainTabs(),
      },

      // ✅ Start App Here
      initialRoute: AppRoutes.mainTabs,
    );
  }
}
