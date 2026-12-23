import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'constants.dart';
import 'screens/splash_screen.dart';
import 'services/booking_service.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyBSqcgLNGhz-DKAKzW4DvNsJlPhbfT7Eo4",
      authDomain: "shotflow-4e734.firebaseapp.com",
      projectId: "shotflow-4e734",
      storageBucket: "shotflow-4e734.firebasestorage.app",
      messagingSenderId: "34759229946",
      appId: "1:34759229946:web:b7482ba4ad5ccf486ee443",
      measurementId: "G-KBDC85DTXM",
    ),
  );
  listenToShoots();
  runApp(const ShotFlowApp());
}

class ShotFlowApp extends StatelessWidget {
  const ShotFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        return MaterialApp(
          title: 'ShotFlow',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: kPrimaryColor,
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: kPrimaryColor,
            scaffoldBackgroundColor: kDarkBg,
            cardColor: kCardDark,
            appBarTheme: const AppBarTheme(
              backgroundColor: kDarkBg,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}