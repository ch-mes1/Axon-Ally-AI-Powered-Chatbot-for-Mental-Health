import 'package:axon_ally_frontend/screens/splash_screen.dart'; // Import splash screen
import 'package:axon_ally_frontend/services/auth/auth_service.dart';
import 'package:axon_ally_frontend/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (context) => AuthService(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Axon Ally',
      theme: AppTheme.lightTheme, // Only use the light theme
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(), // Start with the splash screen
    );
  }
}
