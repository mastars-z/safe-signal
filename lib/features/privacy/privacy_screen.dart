import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../shared/widgets.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = appState.settings;
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Safety & privacy'), actions: const [SosChip()]),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SafeCard(
              child: Column(children: [
                SwitchListTile(
                  title: const Text('Share my location during SOS'),
                  subtitle: const Text('Off by default. Only trusted contacts receive it, never professionals.'),
                  value: s.shareLocationInSos,
                  onChanged: (v) { s.shareLocationInSos = v; appState.refresh(); },
                ),
                SwitchListTile(
                  title: const Text('Allow escalation if nobody responds'),
                  subtitle: const Text('Off by default. In this prototype escalation is a SIMULATION; no real police are contacted.'),
                  value: s.escalationEnabled,
                  onChanged: (v) { s.escalationEnabled = v; appState.refresh(); },
                ),
                SwitchListTile(
                  title: const Text('Hide message previews in notifications'),
                  value: s.hideNotificationPreviews,
                  onChanged: (v) { s.hideNotificationPreviews = v; appState.refresh(); },
                ),
                ListTile(
                  title: const Text('Wait for a response before escalating'),
                  trailing: DropdownButton<int>(
                    value: s.responseSeconds,
                    items: const [
                      DropdownMenuItem(value: 20, child: Text('20 s (demo)')),
                      DropdownMenuItem(value: 60, child: Text('1 min')),
                      DropdownMenuItem(value: 180, child: Text('3 min')),
                      DropdownMenuItem(value: 300, child: Text('5 min')),
                    ],
                    onChanged: (v) { s.responseSeconds = v!; appState.refresh(); },
                  ),
                ),
              ]),
            ),
            const SafeCard(
              child: Text(
                'What we keep: your pseudonym, your requests and messages, and your trusted contacts. '
                'Location is stored separately and only for emergency alerts. '
                'Organizations only see what you choose to share for each request.',
                style: TextStyle(fontSize: 13),
              ),
            ),
            OutlinedButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Delete my data?'),
                    content: const Text('This removes your requests, messages, contacts and alert history.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                    ],
                  ),
                );
                if (ok == true) appState.deleteMyData();
              },
              child: const Text('Delete my data'),
            ),
          ],
        ),
      ),
    );
  }
}
