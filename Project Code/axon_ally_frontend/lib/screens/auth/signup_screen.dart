import 'package:axon_ally_frontend/components/custom_button.dart';
import 'package:axon_ally_frontend/components/custom_textfield.dart';
import 'package:axon_ally_frontend/services/auth/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SignUpScreen extends StatefulWidget {
  final void Function()? onTap;
  const SignUpScreen({super.key, required this.onTap});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  bool _isLoading = false;

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  void signUp() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      _showError("Passwords don't match!");
      return;
    }
    if (_passwordController.text.length < 8) {
      _showError("Password must be at least 8 characters.");
      return;
    }
    setState(() => _isLoading = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final fullName =
          "${_firstNameController.text.trim()} ${_lastNameController.text.trim()}";
      await authService.signUpWithEmailPassword(
          _emailController.text.trim(), _passwordController.text.trim(),
          name: fullName);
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
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset('assets/images/logo_bgr.png', height: 60),
                const SizedBox(height: 16),
                Text('Join Axon Ally',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall),
                Text('Start your wellness journey',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 32),
                Row(children: [
                  Expanded(
                      child: CustomTextField(
                          controller: _firstNameController,
                          labelText: 'First Name')),
                  const SizedBox(width: 16),
                  Expanded(
                      child: CustomTextField(
                          controller: _lastNameController,
                          labelText: 'Last Name')),
                ]),
                const SizedBox(height: 16),
                CustomTextField(
                    controller: _emailController,
                    labelText: 'Email Address',
                    keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 16),
                CustomTextField(
                    controller: _passwordController,
                    labelText: 'Create a password',
                    obscureText: true),
                const Padding(
                    padding: EdgeInsets.only(top: 8, left: 12),
                    child: Text("At least 8 characters",
                        style: TextStyle(fontSize: 12, color: Colors.grey))),
                const SizedBox(height: 16),
                CustomTextField(
                    controller: _confirmPasswordController,
                    labelText: 'Confirm Password',
                    obscureText: true),
                const SizedBox(height: 24),
                CustomButton(
                    text: 'Continue', isLoading: _isLoading, onPressed: signUp),
                const SizedBox(height: 24),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text("Already have an account?"),
                  GestureDetector(
                    onTap: widget.onTap,
                    child: Text(' Login',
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
