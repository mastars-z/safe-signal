import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';

class ServiceDetailsScreen extends StatelessWidget {
  final SupportService service;
  const ServiceDetailsScreen({super.key, required this.service});

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 110, child: Text(k, style: const TextStyle(color: Colors.black54))),
          Expanded(child: Text(v)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final s = service;
    return Scaffold(
      appBar: AppBar(title: Text(s.orgName), actions: const [SosChip()]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SafeCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(s.description),
              const Divider(height: 28),
              _row('Category', s.category.label),
              _row('Location', s.location),
              _row('Availability', s.availability),
              _row('Languages', s.languages.join(', ')),
              _row('Eligibility', s.eligibility),
              _row('Contact', s.contactPreferences),
              _row('Verification', s.verified ? 'Verified by SafeSignal' : 'Not verified'),
            ]),
          ),
          if (s.requiresIdentity)
            const SimBanner(
                'This service needs some identifying details before it can help you. You choose what to share on the next screen.'),
          FilledButton(
            onPressed: () {
              if (!appState.signedIn) {
                Navigator.pushNamed(context, '/login');
              } else {
                Navigator.pushNamed(context, '/request', arguments: s);
              }
            },
            child: Text(appState.signedIn ? 'Request support' : 'Sign in with a pseudonym to request'),
          ),
        ],
      ),
    );
  }
}
