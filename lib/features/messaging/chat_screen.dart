import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_state.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';

class ChatScreen extends StatefulWidget {
  final Referral referral;
  const ChatScreen({super.key, required this.referral});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _report() async {
    final c = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Report conduct'),
        content: TextField(
            controller: c, maxLines: 3,
            decoration: const InputDecoration(hintText: 'What happened?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
              onPressed: () => Navigator.pop(context, c.text),
              child: const Text('Send report')),
        ],
      ),
    );
    if (text != null && text.trim().isNotEmpty) {
      appState.reportConduct(widget.referral, text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Report sent to SafeSignal administrators.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.referral;
    final isIndividual = appState.role == Role.individual;
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final msgs = appState.messagesFor(r.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(isIndividual ? (r.assignedProfessional ?? r.orgName) : 'Individual (pseudonym)'),
            actions: [
              if (isIndividual)
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'report') _report();
                    if (v == 'leave') {
                      appState.withdraw(r);
                      Navigator.pop(context);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'report', child: Text('Report conduct')),
                    PopupMenuItem(value: 'leave', child: Text('Withdraw from conversation')),
                  ],
                ),
            ],
          ),
          body: Column(children: [
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('Messages are protected in transit and by access rules. They are not end-to-end encrypted.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.black54)),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  for (final m in msgs)
                    Align(
                      alignment: m.from == appState.role ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                        decoration: BoxDecoration(
                          color: m.from == appState.role ? AppColors.navy : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(m.text,
                              style: TextStyle(color: m.from == appState.role ? Colors.white : Colors.black87)),
                          Text(fmtTime(m.at),
                              style: TextStyle(
                                  fontSize: 10,
                                  color: m.from == appState.role ? Colors.white70 : Colors.black45)),
                        ]),
                      ),
                    ),
                ],
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(children: [
                  Expanded(child: TextField(controller: _input, decoration: const InputDecoration(hintText: 'Write a message'))),
                  IconButton(
                    tooltip: 'Send',
                    icon: const Icon(Icons.send),
                    onPressed: () {
                      appState.sendMessage(r.id, _input.text);
                      _input.clear();
                    },
                  ),
                ]),
              ),
            ),
          ]),
        );
      },
    );
  }
}
