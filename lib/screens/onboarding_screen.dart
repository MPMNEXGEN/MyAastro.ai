import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.primaryPurple.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 30,
                  color: AppTheme.primaryPurple,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Welcome to MyAstro AI',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryPurple,
                    ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your daily guidance, Vedic insights, and personalized Jyotish support in your language.',
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const Spacer(),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  LanguageChip(label: 'Hindi'),
                  LanguageChip(label: 'Bengali'),
                  LanguageChip(label: 'Telugu'),
                  LanguageChip(label: 'Tamil'),
                  LanguageChip(label: 'Kannada'),
                  LanguageChip(label: 'Marathi'),
                  LanguageChip(label: 'English'),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Continue'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryPurple,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LanguageChip extends StatelessWidget {
  final String label;

  const LanguageChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.saffron.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.primaryPurple,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
