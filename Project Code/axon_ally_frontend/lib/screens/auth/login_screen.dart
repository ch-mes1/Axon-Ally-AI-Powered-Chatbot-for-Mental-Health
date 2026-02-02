import 'package:axon_ally_frontend/components/custom_button.dart';
import 'package:axon_ally_frontend/components/custom_textfield.dart';
import 'package:axon_ally_frontend/screens/auth/forgot_password_screen.dart';
import 'package:axon_ally_frontend/services/auth/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  final void Function()? onTap;
  const LoginScreen({super.key, required this.onTap});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  void _signIn(Future<void> Function() signInMethod) async {
    setState(() => _isLoading = true);
    try {
      await signInMethod();
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                Image.asset('assets/images/logo_bgr.png', height: 80),
                const SizedBox(height: 20),
                Text('Welcome to Axon Ally',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text('Sign in to continue your wellness journey',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 40),
                CustomTextField(
                    controller: _emailController,
                    labelText: 'Email Address',
                    keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 16),
                CustomTextField(
                    controller: _passwordController,
                    labelText: 'Password',
                    obscureText: true),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const ForgotPasswordScreen())),
                      child: const Text('Forgot Password?')),
                ),
                const SizedBox(height: 10),
                CustomButton(
                  text: 'Sign In',
                  isLoading: _isLoading,
                  onPressed: () => _signIn(() =>
                      authService.signInWithEmailPassword(
                          _emailController.text.trim(),
                          _passwordController.text.trim())),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  const Expanded(child: Divider()),
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text("OR",
                          style: Theme.of(context).textTheme.bodySmall)),
                  const Expanded(child: Divider()),
                ]),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Continue with Google',
                  isLoading: _isLoading,
                  onPressed: () => _signIn(authService.signInWithGoogle),
                  icon:
                      Image.asset('assets/images/google_logo.png', height: 24),
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                ),
                const SizedBox(height: 24),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text("Don't have an account?"),
                  GestureDetector(
                    onTap: widget.onTap,
                    child: Text(' Sign up',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary)),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
