import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }
  runApp(const MemorAidApp());
}

class MemorAidApp extends StatelessWidget {
  const MemorAidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: CareAppState(),
      child: MaterialApp(
        title: 'MemorAid Caregiver',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF6F7FB),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0757D8),
            primary: const Color(0xFF0757D8),
            secondary: const Color(0xFF0B3F9D),
            surface: Colors.white,
          ),
          fontFamily: 'Roboto',
        ),
        home: const LoginScreen(),
      ),
    );
  }
}