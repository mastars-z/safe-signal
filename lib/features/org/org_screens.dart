import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_state.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';
import '../referrals/my_referrals_screen.dart';

/// Organization admin: sees requests for its services and assigns professionals.
class OrgDashboardScreen extends StatelessWidget {
  const OrgDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final org = appState.organizations.first;
        final active = appState.professionals.where((p) => p.active).toList();
        return Scaffold(
          appBar: AppBar(title: Text(org.name), actions: [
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
              child: Row(children: [
                const Text('Verification:'),
                const SizedBox(width: 8),
                StatusChip(org.status, color: org.status == 'verified' ? AppColors.ok : AppColors.warn),
              ]),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/org/pros'),
              child: const Text('Manage professionals'),
            ),
            const SizedBox(height: 16),
            const Text('Incoming requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            if (appState.referrals.isEmpty)
              const Text('No requests yet. Submit one as an individual to see it here.'),
            for (final r in appState.referrals)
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
                  const SizedBox(height: 8),
                  if (r.status != ReferralStatus.withdrawn)
                    DropdownButton<Professional>(
                      isExpanded: true,
                      hint: Text(r.assignedProfessional == null
                          ? 'Assign a professional'
                          : 'Assigned: ${r.assignedProfessional}'),
                      items: [
                        for (final p in active)
                          DropdownMenuItem(value: p, child: Text('${p.name} - ${p.specialty}')),
                      ],
                      onChanged: (p) => appState.assign(r, p!),
                    ),
                ]),
              ),
          ]),
        );
      },
    );
  }
}

class ProfessionalManagementScreen extends StatelessWidget {
  const ProfessionalManagementScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final name = TextEditingController();
    final spec = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add professional'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
          const SizedBox(height: 8),
          TextField(controller: spec, decoration: const InputDecoration(labelText: 'Role (e.g. Counselor)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add')),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      appState.addProfessional(name.text.trim(), spec.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Professionals')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _add(context),
          icon: const Icon(Icons.person_add_alt),
          label: const Text('Add'),
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          for (final p in appState.professionals)
            SafeCard(
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(p.specialty),
                ])),
                Switch(
                  value: p.active,
                  onChanged: (_) => appState.toggleProfessional(p),
                ),
                Text(p.active ? 'Active' : 'Disabled'),
              ]),
            ),
        ]),
      ),
    );
  }
}
