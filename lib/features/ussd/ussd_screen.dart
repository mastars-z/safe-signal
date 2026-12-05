import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';

/// Interactive USSD SIMULATOR. No telecom network is involved. Real USSD needs
/// a telecom-provider integration (a short code + USSD gateway).
class UssdScreen extends StatefulWidget {
  const UssdScreen({super.key});
  @override
  State<UssdScreen> createState() => _UssdScreenState();
}

class _UssdScreenState extends State<UssdScreen> {
  static const _main =
      'SafeSignal\n1 Emergency help\n2 Find services\n3 Legal help\n4 Health support\n5 Counseling\n6 Safe check-in';
  String _screen = _main;
  String _state = 'main'; // main | sosConfirm | end
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _request(ServiceCategory c) {
    final s = appState.services.firstWhere((s) => s.category == c);
    appState.submitReferral(s, [], 'Requested via USSD (simulated)');
    _screen = 'Request sent anonymously to ${s.orgName}.\nThey can reply by SMS in the real system.\n\n0 Back';
    _state = 'end';
  }

  Future<void> _send() async {
    final v = _input.text.trim();
    _input.clear();
    if (v.isEmpty) return;
    if (v == '0') {
      setState(() { _screen = _main; _state = 'main'; });
      return;
    }
    if (_state == 'main') {
      switch (v) {
        case '1':
          setState(() {
            _screen = 'Send emergency alert to your trusted contacts?\n1 Confirm\n2 Cancel';
            _state = 'sosConfirm';
          });
        case '2':
          setState(() {
            _screen = 'Services:\n${appState.services.take(4).map((s) => '- ${s.title}').join('\n')}\n\n0 Back';
            _state = 'end';
          });
        case '3': setState(() => _request(ServiceCategory.legal));
        case '4': setState(() => _request(ServiceCategory.health));
        case '5': setState(() => _request(ServiceCategory.counseling));
        case '6':
          appState.checkIn();
          setState(() { _screen = 'Check-in saved. Stay safe.\n\n0 Back'; _state = 'end'; });
        default:
          setState(() => _screen = 'Invalid choice.\n\n$_main');
      }
    } else if (_state == 'sosConfirm') {
      if (v == '1') {
        final a = await appState.triggerSos(source: 'USSD (simulated)');
        if (!mounted) return;
        setState(() {
          _screen = 'Alert ${a.id} created for ${a.recipients.length} contact(s). '
              'Delivery is NOT guaranteed without network coverage.\n\n0 Back';
          _state = 'end';
        });
      } else {
        setState(() { _screen = _main; _state = 'main'; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Phone-menu (USSD) demo')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const SimBanner('SIMULATION: no mobile network or telecom provider is used here.'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(16)),
          child: Text(_screen,
              style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 15)),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: TextField(
              controller: _input,
              keyboardType: TextInputType.number,
              onSubmitted: (_) => _send(),
              decoration: const InputDecoration(hintText: 'Enter option number'),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(90, 52)),
            onPressed: _send,
            child: const Text('Send'),
          ),
        ]),
      ]),
    );
  }
}
