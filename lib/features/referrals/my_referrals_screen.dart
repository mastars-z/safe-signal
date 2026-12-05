import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_state.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';

Color statusColor(ReferralStatus s) => switch (s) {
      ReferralStatus.completed => AppColors.ok,
      ReferralStatus.withdrawn || ReferralStatus.unableToContact => Colors.grey,
      ReferralStatus.submitted => AppColors.warn,
      _ => AppColors.navy,
    };

class MyReferralsScreen extends StatelessWidget {
  const MyReferralsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('My referrals'), actions: const [SosChip()]),
        body: appState.referrals.isEmpty
            ? const Center(child: Text('No requests yet.'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final r in appState.referrals)
                    SafeCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(
                              child: Text(r.serviceTitle,
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16))),
                          StatusChip(r.status.label, color: statusColor(r.status)),
                        ]),
                        Text(r.orgName, style: const TextStyle(color: Colors.black54)),
                        const SizedBox(height: 6),
                        Text(r.disclosedFields.isEmpty
                            ? 'Sent anonymously'
                            : 'Shared: ${r.disclosedFields.join(", ")}',
                            style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 8),
                        Row(children: [
                          if (r.chatAvailable)
                            TextButton.icon(
                              icon: const Icon(Icons.chat_bubble_outline),
                              label: const Text('Messages'),
                              onPressed: () => Navigator.pushNamed(context, '/chat', arguments: r),
                            ),
                          if (r.status != ReferralStatus.withdrawn &&
                              r.status != ReferralStatus.completed)
                            TextButton(
                              onPressed: () => appState.withdraw(r),
                              child: const Text('Withdraw'),
                            ),
                        ]),
                      ]),
                    ),
                ],
              ),
      ),
    );
  }
}
