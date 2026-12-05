import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_state.dart';
import '../../shared/widgets.dart';

/// Admin: verify organizations, review conduct reports, see the audit log.
/// Admins deliberately cannot read message contents or locations.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Administrator'),
            actions: [
              IconButton(
                tooltip: 'Sign out',
                icon: const Icon(Icons.logout),
                onPressed: () {
                  appState.signOut();
                  Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
                },
              ),
            ],
            bottom: const TabBar(isScrollable: true, tabs: [
              Tab(text: 'Organizations'),
              Tab(text: 'Reports'),
              Tab(text: 'Categories'),
              Tab(text: 'Audit log'),
            ]),
          ),
          body: TabBarView(children: [
            ListView(padding: const EdgeInsets.all(16), children: [
              for (final o in appState.organizations)
                SafeCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(o.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                      StatusChip(o.status,
                          color: o.status == 'verified'
                              ? AppColors.ok
                              : o.status == 'suspended' ? AppColors.sos : AppColors.warn),
                    ]),
                    Wrap(spacing: 8, children: [
                      if (o.status != 'verified')
                        TextButton(onPressed: () => appState.setOrgStatus(o, 'verified'), child: const Text('Approve')),
                      if (o.status != 'suspended')
                        TextButton(onPressed: () => appState.setOrgStatus(o, 'suspended'), child: const Text('Suspend')),
                    ]),
                  ]),
                ),
            ]),
            ListView(padding: const EdgeInsets.all(16), children: [
              if (appState.reports.isEmpty) const Text('No conduct reports.'),
              for (final r in appState.reports)
                SafeCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Professional: ${r.professional}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(r.description),
                    Text(fmtTime(r.at), style: const TextStyle(fontSize: 11)),
                  ]),
                ),
            ]),
            ListView(padding: const EdgeInsets.all(16), children: [
              for (final c in appState.adminCategories) SafeCard(child: Text(c)),
            ]),
            ListView(padding: const EdgeInsets.all(16), children: [
              const SimBanner('Audit entries show actions only, never message contents or locations.'),
              for (final e in appState.auditLog) Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(e, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
