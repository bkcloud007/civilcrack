import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'screens/dashboard_screen.dart';

void main() {
  // Ensure transparent status bar for immersive design
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: AppTheme.deepSpaceBlue,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  
  runApp(const CivilAuraApp());
}

class CivilAuraApp extends StatelessWidget {
  const CivilAuraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CivilAura',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const DashboardScreen(),
    );
  }
}
