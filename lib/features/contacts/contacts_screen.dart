import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../shared/widgets.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add trusted contact'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
          const SizedBox(height: 8),
          TextField(controller: phone, keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone number')),
          const SizedBox(height: 8),
          const Text('Only add people who know and agree to receive emergency messages from you.',
              style: TextStyle(fontSize: 12)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add')),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty && phone.text.trim().isNotEmpty) {
      appState.addContact(name.text.trim(), phone.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Trusted contacts'), actions: const [SosChip()]),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _add(context),
          icon: const Icon(Icons.add),
          label: const Text('Add contact'),
        ),
        body: appState.contacts.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No contacts yet. Without contacts, an SOS alert has nobody to notify.',
                      textAlign: TextAlign.center),
                ))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final c in appState.contacts)
                    SafeCard(
                      child: Row(children: [
                        const Icon(Icons.person_outline),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(c.phone),
                        ])),
                        IconButton(
                          tooltip: 'Remove ${c.name}',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => appState.removeContact(c),
                        ),
                      ]),
                    ),
                ],
              ),
      ),
    );
  }
}
