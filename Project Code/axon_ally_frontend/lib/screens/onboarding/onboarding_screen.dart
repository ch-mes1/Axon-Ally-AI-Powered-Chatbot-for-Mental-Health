import 'package:axon_ally_frontend/screens/main/home_screen.dart';
import 'package:axon_ally_frontend/components/custom_button.dart';
import 'package:axon_ally_frontend/utils/app_theme.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.page != null) {
        setState(() => _currentPage = _pageController.page!.round());
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userName = user?.displayName?.isNotEmpty == true
        ? user!.displayName!
        : (user?.email?.split('@')[0] ?? 'there');
    final primaryColor = Theme.of(context).colorScheme.primary;

    final List<Widget> onboardingPages = [
      _buildOnboardingPage(
        icon: Icons.favorite_outline,
        iconColor: AppTheme.cyanAccent,
        title: 'Welcome to Axon Ally',
        description:
            "Hi $userName! I'm here to provide a safe, supportive space for you.",
        content: const Text(
            "Mental health is just as important as physical health. You deserve support, understanding, and care.",
            textAlign: TextAlign.center),
      ),
      _buildOnboardingPage(
        icon: Icons.lock_outline,
        iconColor: primaryColor,
        title: 'Your Privacy Matters',
        description:
            "Your conversations are private and secure. We are committed to protecting your information.",
        content: Column(children: [
          _buildFeatureCard(Icons.shield_outlined, "Secure Conversations",
              "Your messages are handled with care."),
          _buildFeatureCard(Icons.no_encryption_gmailerrorred,
              "No Data Sharing", "We never share your personal information."),
        ]),
      ),
      _buildOnboardingPage(
        icon: Icons.access_time,
        iconColor: AppTheme.greenAccent,
        title: 'Available When You Need',
        description:
            "I'm here 24/7 to support you through whatever you're going through.",
        content: Column(children: [
          _buildFeatureCard(Icons.check_circle_outline, "Always available", "",
              color: AppTheme.greenAccent),
          _buildFeatureCard(Icons.check_circle_outline, "Instant responses", "",
              color: AppTheme.greenAccent),
          _buildFeatureCard(Icons.check_circle_outline, "No appointments", "",
              color: AppTheme.greenAccent),
        ]),
      ),
      _buildOnboardingPage(
        icon: Icons.rocket_launch_outlined,
        iconColor: Colors.orange,
        title: "Let's Get Started",
        description:
            "You're all set! Remember, it's okay to not be okay. I'm here to listen.",
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12)),
          child: Column(children: [
            Text(
                '"The greatest revolution...is the discovery that human beings, by changing the inner attitudes of their minds, can change the outer aspects of their lives."',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Theme.of(context).textTheme.bodyMedium?.color)),
            const SizedBox(height: 8),
            Text("- William James",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color)),
          ]),
        ),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          child: Column(
            children: [
              Expanded(
                  child: PageView(
                      controller: _pageController, children: onboardingPages)),
              const SizedBox(height: 20),
              DotsIndicator(
                dotsCount: onboardingPages.length,
                position: _currentPage,
                decorator: DotsDecorator(
                  activeColor: primaryColor,
                  size: const Size.square(9.0),
                  activeSize: const Size(18.0, 9.0),
                  activeShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.0)),
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: _currentPage == onboardingPages.length - 1
                    ? 'Start Chatting'
                    : 'Continue',
                onPressed: () {
                  if (_currentPage == onboardingPages.length - 1) {
                    _navigateToHome();
                  } else {
                    _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeIn);
                  }
                },
              ),
              TextButton(
                  onPressed: _navigateToHome,
                  child: const Text('Skip introduction')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOnboardingPage({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
    required Widget content,
  }) {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      CircleAvatar(
          radius: 40,
          backgroundColor: iconColor.withOpacity(0.1),
          child: Icon(icon, size: 40, color: iconColor)),
      const SizedBox(height: 30),
      Text(title,
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center),
      const SizedBox(height: 16),
      Text(description,
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center),
      const SizedBox(height: 30),
      content,
    ]);
  }

  Widget _buildFeatureCard(IconData icon, String title, String subtitle,
      {Color? color}) {
    // Corrected typo from 'githcontext' to 'context'
    final themeColor = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: themeColor.withOpacity(0.1)),
      ),
      child: Row(children: [
        Icon(icon, color: themeColor),
        const SizedBox(width: 16),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            if (subtitle.isNotEmpty)
              Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(subtitle,
                      style: Theme.of(context).textTheme.bodySmall)),
          ]),
        ),
      ]),
    );
  }
}
