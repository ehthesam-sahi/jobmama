import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../common/custom_button.dart';
import '../common/custom_textfield.dart';
import 'login_screen.dart';
import '../dashboard/home_screen.dart';

class SignupScreen extends StatefulWidget {
  static const routeName = '/signup';
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool loading = false;
  final auth = AuthService();

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    setState(() => loading = true);
    try {
      await auth.signUp(email: emailCtrl.text.trim(), password: passCtrl.text);
      // Attempt login right after signup for a smoother flow.
      await auth.signIn(email: emailCtrl.text.trim(), password: passCtrl.text);
      if (mounted) {
        Navigator.pushReplacementNamed(context, HomeScreen.routeName);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Signup failed: $e')),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign up')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CustomTextField(
              controller: emailCtrl,
              hint: 'Email',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: passCtrl,
              hint: 'Password',
              obscure: true,
            ),
            const SizedBox(height: 16),
            CustomButton(label: 'Create account', onPressed: _signup, loading: loading),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, LoginScreen.routeName),
              child: const Text('Have an account? Log in'),
            ),
          ],
        ),
      ),
    );
  }
}