import 'package:flutter/material.dart';

import '../widgets/shared_widgets.dart';
import 'dashboard_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _passwordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  children: [
                    const SizedBox(height: 64),
                    const MemorAidLogo(size: 72),
                    const SizedBox(height: 60),
                    const LoginField(
                      label: 'Email',
                      hint: 'Email address',
                      icon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 20),
                    LoginField(
                      label: 'Password',
                      hint: 'Password',
                      icon: Icons.lock_outline,
                      trailing: _passwordVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      obscureText: !_passwordVisible,
                      onTrailingPressed: () => setState(() => _passwordVisible = !_passwordVisible),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const DashboardShell(initialIndex: 1),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Log In',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: () => _showInfoDialog(
                        'Password reset',
                        'A reset link would be sent to the caregiver email address.',
                      ),
                      child: const Text(
                        'Forgot password?',
                        style: TextStyle(
                          color: AppColors.blue,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    const Text(
                      "Don't have an account?",
                      style: TextStyle(color: AppColors.ink, fontSize: 16),
                    ),
                    TextButton(
                      onPressed: () => _showInfoDialog(
                        'Request access',
                        'Your access request has been prepared for the care team administrator.',
                      ),
                      child: const Text(
                        'Request Access',
                        style: TextStyle(
                          color: AppColors.navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'SECURE PROFESSIONAL ACCESS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFC6C8CF),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showInfoDialog(String title, String message) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class LoginField extends StatelessWidget {
  const LoginField({
    required this.label,
    required this.hint,
    required this.icon,
    this.trailing,
    this.obscureText = false,
    this.keyboardType,
    this.onTrailingPressed,
    super.key,
  });

  final String label;
  final String hint;
  final IconData icon;
  final IconData? trailing;
  final bool obscureText;
  final TextInputType? keyboardType;
  final VoidCallback? onTrailingPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      textField: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            obscureText: obscureText,
            keyboardType: keyboardType,
            textInputAction: obscureText ? TextInputAction.done : TextInputAction.next,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: Color(0xFFB9BBC5),
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: Icon(icon, color: AppColors.muted, size: 22),
              suffixIcon: trailing == null
                  ? null
                  : IconButton(
                      tooltip: obscureText ? 'Show password' : 'Hide password',
                      onPressed: onTrailingPressed,
                      icon: Icon(trailing, color: AppColors.muted, size: 22),
                    ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Color(0xFFBCC4D6), width: 1.7),
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: AppColors.blue, width: 2.2),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
