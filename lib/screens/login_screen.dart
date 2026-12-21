import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/corkboard_background.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isObsecure = true;
  bool _loading = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _key = GlobalKey<FormState>();
  int _shake = 0;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_key.currentState!.validate()) {
      setState(() => _shake++);
      return;
    }
    setState(() => _loading = true);
    try {
      await signIn(
          _emailController.text.trim(), _passwordController.text);
    } catch (e) {
      if (!mounted) return;
      setState(() => _shake++);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyError(e))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CorkboardBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _key,
                child: Column(
                  children: [
                    const AppLogo(size: 110),
                    const SizedBox(height: 10),
                    Text('Lost & Found', style: AppTheme.marker(38))
                        .animate()
                        .fadeIn(delay: 200.ms)
                        .slideY(begin: 0.3),
                    Text('CAMPUS',
                            style: AppTheme.marker(20, color: AppTheme.lost)
                                .copyWith(letterSpacing: 8))
                        .animate()
                        .fadeIn(delay: 350.ms),
                    const SizedBox(height: 6),
                    const Text('Lost something? Found something?\nPin it to the board.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.inkSoft))
                        .animate()
                        .fadeIn(delay: 450.ms),
                    const SizedBox(height: 26),
                    Column(
                      children: [
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            hintText: 'Enter your Email',
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Email is required";
                            }
                            if (!value.contains('@')) {
                              return "Enter a valid email";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: isObsecure,
                          decoration: InputDecoration(
                            hintText: 'Enter your Password',
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_rounded),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  isObsecure = !isObsecure;
                                });
                              },
                              icon: Icon(isObsecure
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Password is required";
                            }
                            if (value.length < 8) {
                              return "Password must be at least 8 characters";
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) => _login(),
                        ),
                      ],
                    )
                        .animate(key: ValueKey(_shake))
                        .shake(hz: _shake == 0 ? 0 : 5, duration: 400.ms),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _login,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.5, color: Colors.white))
                              : const Text('Login'),
                        ),
                      ),
                    ).animate().fadeIn(delay: 550.ms).slideY(begin: 0.4),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/register'),
                      child: const Text.rich(TextSpan(
                        text: 'New here? ',
                        style: TextStyle(color: AppTheme.inkSoft),
                        children: [
                          TextSpan(
                              text: 'Create an account',
                              style: TextStyle(
                                  color: AppTheme.ink,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline)),
                        ],
                      )),
                    ).animate().fadeIn(delay: 650.ms),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
