import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool isLogin = true;
  bool loading = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => loading = true);
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<TripAuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('TripNest', textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  const Text('Travel together. Split smarter.', textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  TextField(controller: email, keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email')),
                  const SizedBox(height: 12),
                  TextField(controller: password, obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password')),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: loading ? null : () => _run(() => isLogin
                        ? auth.loginWithEmail(email: email.text, password: password.text)
                        : auth.signUpWithEmail(email: email.text, password: password.text)),
                    child: Text(loading ? 'Please wait...' : (isLogin ? 'Login' : 'Create Account')),
                  ),
                  TextButton(
                    onPressed: () => setState(() => isLogin = !isLogin),
                    child: Text(isLogin ? 'New here? Create account' : 'Already have account? Login'),
                  ),
                  TextButton(
                    onPressed: () => _run(() => auth.sendPasswordReset(email.text)),
                    child: const Text('Forgot password?'),
                  ),
                  const Divider(height: 32),
                  OutlinedButton.icon(
                    onPressed: loading ? null : () => _run(auth.loginWithGoogle),
                    icon: const Icon(Icons.g_mobiledata_rounded),
                    label: const Text('Continue with Google'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
