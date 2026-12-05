import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_state.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              const Icon(Icons.shield_outlined, size: 64, color: AppColors.navy),
              const SizedBox(height: 16),
              const Text('SafeSignal',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy)),
              const SizedBox(height: 8),
              const Text('Confidential support, whenever you need it.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
              const SizedBox(height: 40),
              FilledButton(
                onPressed: () {
                  appState.signOut();
                  Navigator.pushNamed(context, '/directory');
                },
                child: const Text('Browse support services'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.pushNamed(context, '/login'),
                child: const Text('Sign in or create an account'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/ussd'),
                child: const Text('No internet? Try the phone-menu (USSD) demo'),
              ),
              const SizedBox(height: 32),
              const Text(
                'You can browse without an account or any personal details. '
                'No app can promise complete anonymity: your phone, network '
                'and some services may still be able to identify you. '
                'We only ask for what is needed.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
