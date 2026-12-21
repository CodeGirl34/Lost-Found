import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/corkboard_background.dart';

class VerifyEmailScreen extends StatefulWidget {
  final VoidCallback onVerified;
  const VerifyEmailScreen({super.key, required this.onVerified});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _checking = false;

  Future<void> _check() async {
    setState(() => _checking = true);
    final ok = await checkEmailVerified();
    if (!mounted) return;
    setState(() => _checking = false);
    if (ok) {
      widget.onVerified();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Not verified yet. Check your inbox (and spam).')));
    }
  }

  Future<void> _resend() async {
    await resendVerification();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Email sent again!')));
  }

  @override
  Widget build(BuildContext context) {
    final email = currentUser()?.email ?? '';
    return Scaffold(
      body: CorkboardBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  Container(
                    width: 130,
                    height: 130,
                    decoration: stickerBox(color: AppTheme.sky, radius: 65),
                    child: const Icon(Icons.mark_email_unread_rounded,
                        size: 64, color: Colors.white),
                  )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .moveY(begin: -6, end: 6, duration: 1200.ms, curve: Curves.easeInOutSine)
                      .rotate(begin: -0.03, end: 0.03, duration: 1200.ms),
                  const SizedBox(height: 26),
                  Text('Check your email', style: AppTheme.marker(30)),
                  const SizedBox(height: 10),
                  Text(
                    'We sent a verification link to\n$email\n\nOpen it, then come back and tap the button.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.inkSoft),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _checking ? null : _check,
                      icon: const Icon(Icons.verified_rounded),
                      label: Text(_checking ? 'Checking...' : "I've verified"),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(onPressed: _resend, child: const Text('Resend email')),
                  TextButton(
                    onPressed: signOut,
                    child: const Text('Use another account',
                        style: TextStyle(color: AppTheme.inkSoft)),
                  ),
                ],
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.08),
            ),
          ),
        ),
      ),
    );
  }
}
