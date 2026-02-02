import 'package:axon_ally_frontend/screens/main/home_screen.dart';
import 'package:axon_ally_frontend/screens/auth/login_or_signup_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Show a loading indicator while checking auth state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // If user is logged in, show the main app (HomeScreen)
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          // If user is not logged in, show the login/signup flow
          else {
            return const LoginOrSignUpScreen();
          }
        },
      ),
    );
  }
}
