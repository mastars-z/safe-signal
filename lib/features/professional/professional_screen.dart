import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';
import '../referrals/my_referrals_screen.dart';

/// Professional: sees ONLY referrals assigned to them.
class ProfessionalScreen extends StatelessWidget {
  const ProfessionalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final me = appState.currentProfessional!;
        final mine = appState.assignedToMe;
        return Scaffold(
          appBar: AppBar(title: Text('${me.name} - ${me.specialty}'), actions: [
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: () {
                appState.signOut();
                Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
              },
            ),
          ]),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            SafeCard(
              child: SwitchListTile(
                title: const Text('Available for new support'),
                value: me.available,
                onChanged: (_) => appState.toggleAvailability(me),
              ),
            ),
            if (mine.isEmpty)
              const Text('Nothing assigned to you yet. Ask your organization admin to assign a request.'),
            for (final r in mine)
              SafeCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(r.serviceTitle, style: const TextStyle(fontWeight: FontWeight.w600))),
                    StatusChip(r.status.label, color: statusColor(r.status)),
                  ]),
                  Text(r.disclosedFields.isEmpty
                      ? 'Anonymous inquiry'
                      : 'Shared: ${r.disclosedFields.join(", ")}'),
                  if (r.note.isNotEmpty) Text('"${r.note}"'),
                  Wrap(spacing: 8, children: [
                    if (r.status == ReferralStatus.submitted)
                      FilledButton(
                        style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
                        onPressed: () => appState.acknowledge(r),
                        child: const Text('Acknowledge'),
                      ),
                    if (r.chatAvailable)
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/chat', arguments: r),
                        child: const Text('Open chat'),
                      ),
                    if (r.status != ReferralStatus.submitted && r.status != ReferralStatus.withdrawn)
                      PopupMenuButton<ReferralStatus>(
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('Update status'),
                        ),
                        onSelected: (s) => appState.setStatus(r, s),
                        itemBuilder: (_) => [
                          for (final s in [
                            ReferralStatus.inProgress,
                            ReferralStatus.completed,
                            ReferralStatus.referredElsewhere,
                            ReferralStatus.unableToContact,
                          ])
                            PopupMenuItem(value: s, child: Text(s.label)),
                        ],
                      ),
                  ]),
                ]),
              ),
          ]),
        );
      },
    );
  }
}
