import 'package:flutter/material.dart';

import 'theme/pulse_theme.dart';
import 'screens/splash_screen.dart';

class PulseOneApp extends StatelessWidget {
  const PulseOneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PulseOne',
      theme: PulseTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}

