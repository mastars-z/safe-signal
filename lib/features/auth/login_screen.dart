import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  Role _role = Role.individual;
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SimBanner(
              'Demo mode: no real account is created. Pick a role to explore each part of the app.'),
          const Text('I am...', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final r in Role.values)
              ChoiceChip(
                label: Text(switch (r) {
                  Role.individual => 'Seeking support',
                  Role.organization => 'Organization admin',
                  Role.professional => 'Professional',
                  Role.admin => 'SafeSignal admin',
                }),
                selected: _role == r,
                onSelected: (_) => setState(() => _role = r),
              ),
          ]),
          const SizedBox(height: 20),
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Pseudonym (not your real name)',
              helperText: 'Choose any name. You do not need an email or phone to try the demo.',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              appState.signIn(_role, _name.text);
              Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false);
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }
}
