import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/corkboard_background.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _key = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool isObsecure = true;
  bool _loading = false;
  bool _agreed = false;

  void _showRules() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.paper,
        title: Text('Community rules', style: AppTheme.marker(22)),
        content: const SingleChildScrollView(
          child: Text(
            'Lost & Found Campus is for reuniting people with their things.\n\n'
            '- Only post real lost or found items.\n'
            '- No offensive, abusive, hateful, sexual or violent content.\n'
            '- No spam, ads or fake posts.\n'
            "- Don't share other people's private information.\n"
            "- Never ask for money to return someone's item.\n\n"
            'There is zero tolerance for objectionable content or abusive '
            'users. You can report any post or block any person from the '
            'post screen. Reported posts are reviewed within 24 hours, and '
            'content that breaks these rules is removed and its author '
            'banned.',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Got it')),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_key.currentState!.validate()) return;
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please agree to the community rules first.')));
      return;
    }
    setState(() => _loading = true);
    try {
      final user = await register(_emailController.text.trim(), _passwordController.text);
      if (user != null) {
        await getOrCreateProfile(user.uid, user.email ?? '');
        if (_nameController.text.trim().isNotEmpty) {
          await renameUser(user.uid, _nameController.text.trim());
        }
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyError(e))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fields = <Widget>[
      TextFormField(
        controller: _nameController,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
            labelText: 'Your name', prefixIcon: Icon(Icons.person_rounded)),
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Name is required' : null,
      ),
      TextFormField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(
            labelText: 'Email', prefixIcon: Icon(Icons.email_rounded)),
        validator: (v) {
          if (v == null || v.isEmpty) return 'Email is required';
          if (!v.contains('@')) return 'Enter a valid email';
          return null;
        },
      ),
      TextFormField(
        controller: _passwordController,
        obscureText: isObsecure,
        decoration: InputDecoration(
          labelText: 'Password',
          prefixIcon: const Icon(Icons.lock_rounded),
          suffixIcon: IconButton(
            onPressed: () => setState(() => isObsecure = !isObsecure),
            icon: Icon(isObsecure
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded),
          ),
        ),
        validator: (v) {
          if (v == null || v.isEmpty) return 'Password is required';
          if (v.length < 8) return 'Password must be at least 8 characters';
          return null;
        },
      ),
      TextFormField(
        controller: _confirmController,
        obscureText: isObsecure,
        decoration: const InputDecoration(
            labelText: 'Confirm password',
            prefixIcon: Icon(Icons.lock_reset_rounded)),
        validator: (v) =>
            v != _passwordController.text ? 'Passwords do not match' : null,
      ),
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Join the board')),
      body: CorkboardBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _key,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: stickerBox(color: AppTheme.sunny),
                    child: const Row(
                      children: [
                        Icon(Icons.mark_email_unread_rounded, size: 34),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "We'll email you a link to verify your account, "
                            'so only real students can post.',
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn().rotate(begin: -0.04, curve: Curves.easeOutBack),
                  const SizedBox(height: 22),
                  for (var i = 0; i < fields.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: fields[i]
                          .animate()
                          .fadeIn(delay: (120 * i).ms)
                          .slideX(begin: 0.15, curve: Curves.easeOutCubic),
                    ),
                  Row(
                    children: [
                      Checkbox(
                        value: _agreed,
                        onChanged: (v) => setState(() => _agreed = v ?? false),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: _showRules,
                          child: const Text.rich(TextSpan(children: [
                            TextSpan(text: 'I agree to the '),
                            TextSpan(
                                text: 'community rules',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    decoration: TextDecoration.underline)),
                          ])),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _loading ? null : _register,
                      icon: _loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white))
                          : const Icon(Icons.how_to_reg_rounded),
                      label: const Text('Create account'),
                    ),
                  ).animate().fadeIn(delay: 500.ms).scale(begin: const Offset(0.9, 0.9)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
