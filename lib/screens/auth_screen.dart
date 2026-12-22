import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool register = false, busy = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      final auth = FirebaseAuth.instance;
      register
          ? await auth.createUserWithEmailAndPassword(
          email: email.text.trim(), password: password.text)
          : await auth.signInWithEmailAndPassword(
          email: email.text.trim(), password: password.text);
    } on FirebaseAuthException catch (e) {
      if (mounted) snack(context, e.message ?? e.code);
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Form(
          key: form,
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              const Icon(Icons.water_drop, size: 72, color: Colors.blue),
              const Text('HydroTrack',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 28)),
              TextFormField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) =>
                v!.contains('@') ? null : 'Enter a valid email',
              ),
              TextFormField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (v) =>
                v!.length >= 6 ? null : 'At least 6 characters',
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: busy ? null : submit,
                child: Text(register ? 'Register' : 'Log in'),
              ),
              TextButton(
                onPressed: () => setState(() => register = !register),
                child: Text(register
                    ? 'I have an account'
                    : 'Create a new account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
