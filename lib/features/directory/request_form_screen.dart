import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';

enum _Mode { anonymous, selected }

class RequestFormScreen extends StatefulWidget {
  final SupportService service;
  const RequestFormScreen({super.key, required this.service});
  @override
  State<RequestFormScreen> createState() => _RequestFormScreenState();
}

class _RequestFormScreenState extends State<RequestFormScreen> {
  late _Mode _mode =
      widget.service.requiresIdentity ? _Mode.selected : _Mode.anonymous;
  final _note = TextEditingController();
  final _fields = <String, bool>{
    'Pseudonym': true,
    'Phone number': false,
    'General area': false,
  };

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.service;
    final needsId = s.requiresIdentity;
    return Scaffold(
      appBar: AppBar(title: const Text('Request support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(s.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          Text(s.orgName),
          const SizedBox(height: 16),
          if (needsId)
            const SimBanner(
                'This organization requires some identifying details to help you. Anonymous inquiry is not available for this service.'),
          RadioGroup<_Mode>(
            groupValue: _mode,
            onChanged: (v) => setState(() => _mode = v!),
            child: Column(children: [
              RadioListTile<_Mode>(
                value: _Mode.anonymous,
                enabled: !needsId,
                title: const Text('Anonymous inquiry'),
                subtitle: const Text('The organization sees your message only, with no profile details.'),
              ),
              const RadioListTile<_Mode>(
                value: _Mode.selected,
                title: Text('Share selected details'),
                subtitle: Text('You choose exactly what this organization receives.'),
              ),
            ]),
          ),
          if (_mode == _Mode.selected)
            SafeCard(
              child: Column(children: [
                for (final e in _fields.entries)
                  CheckboxListTile(
                    value: e.value,
                    title: Text(e.key),
                    onChanged: (v) => setState(() => _fields[e.key] = v!),
                  ),
              ]),
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'What would you like help with? (optional)',
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Your location is never shared with this organization. You can withdraw this request at any time. '
            'Anonymity is limited by what your device and network reveal.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              final shared = _mode == _Mode.anonymous
                  ? <String>[]
                  : _fields.entries.where((e) => e.value).map((e) => e.key).toList();
              appState.submitReferral(s, shared, _note.text.trim());
              Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false);
              Navigator.pushNamed(context, '/referrals');
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Request submitted.')));
            },
            child: const Text('Submit request'),
          ),
        ],
      ),
    );
  }
}
