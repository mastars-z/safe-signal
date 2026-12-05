import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_state.dart';
import '../../shared/widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final alert = appState.activeAlert;
        final tiles = <(IconData, String, String)>[
          (Icons.search, 'Find support', '/directory'),
          (Icons.assignment_outlined, 'My referrals', '/referrals'),
          (Icons.people_outline, 'Trusted contacts', '/contacts'),
          (Icons.lock_outline, 'Safety & privacy', '/privacy'),
          (Icons.sms_outlined, 'Phone-menu (USSD) demo', '/ussd'),
        ];
        return Scaffold(
          appBar: AppBar(
            title: Text('Hi, ${appState.pseudonym}'),
            actions: const [SosChip()],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (alert != null)
                SafeCard(
                  onTap: () => Navigator.pushNamed(context, '/sos'),
                  child: const Row(children: [
                    Icon(Icons.info_outline, color: AppColors.sos),
                    SizedBox(width: 12),
                    Expanded(child: Text('An emergency alert is active. Tap to see its status.')),
                  ]),
                ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('How can we help today?',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              ),
              for (final t in tiles)
                SafeCard(
                  onTap: () => Navigator.pushNamed(context, t.$3),
                  child: Row(children: [
                    Icon(t.$1, color: AppColors.navy),
                    const SizedBox(width: 16),
                    Expanded(child: Text(t.$2, style: const TextStyle(fontSize: 16))),
                    const Icon(Icons.chevron_right),
                  ]),
                ),
              SafeCard(
                onTap: () {
                  appState.checkIn();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Check-in saved. In the real app your contacts could be told you are safe.')));
                },
                child: Row(children: [
                  const Icon(Icons.check_circle_outline, color: AppColors.ok),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(appState.lastCheckIn == null
                        ? 'Safe check-in'
                        : 'Safe check-in (last: ${fmtTime(appState.lastCheckIn!)})'),
                  ),
                ]),
              ),
              TextButton(
                onPressed: () {
                  appState.signOut();
                  Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
                },
                child: const Text('Sign out'),
              ),
            ],
          ),
        );
      },
    );
  }
}
