import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/patient/screens/patient_landing_page.dart';
import 'state/theme_provider.dart';
import 'ui/theme/pulse_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const PulseOneApp(),
    ),
  );
}

class PulseOneApp extends StatelessWidget {
  const PulseOneApp({super.key});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    return MaterialApp(
      title: 'PulseOne',
      debugShowCheckedModeBanner: false,
      theme: PulseTheme.lightTheme,
      darkTheme: PulseTheme.darkTheme,
      themeMode: tp.themeMode,
      initialRoute: '/',
      routes: {
        '/':             (_) => const LoginScreen(),
        '/signup':       (_) => const SignupScreen(),
        '/patient_home': (_) => const PatientLandingPage(),
      },
    );
  }
}