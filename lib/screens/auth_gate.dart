import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../main.dart';
import '../widgets/corkboard_background.dart';
import '../widgets/pin_loader.dart';
import 'bottom_nav_bar.dart';
import 'login_screen.dart';
import 'verify_email_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authStateChanges(),
      builder: (context, snapshot) {
        Widget page;
        if (snapshot.connectionState == ConnectionState.waiting) {
          page = const Scaffold(
            key: ValueKey('loading'),
            body: CorkboardBackground(child: PinLoader(message: 'Opening the board...')),
          );
        } else {
          final user = currentUser();
          if (user == null) {
            page = const LoginScreen(key: ValueKey('login'));
          } else if (!user.emailVerified) {
            page = VerifyEmailScreen(
              key: const ValueKey('verify'),
              onVerified: () => setState(() {}),
            );
          } else {
            page = BottomNavBar(key: ValueKey(user.uid));
          }
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 600),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween(begin: 0.96, end: 1.0).animate(anim),
              child: child,
            ),
          ),
          child: page,
        );
      },
    );
  }
}
