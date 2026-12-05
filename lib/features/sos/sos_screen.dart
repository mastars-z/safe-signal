import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_state.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';

class SosScreen extends StatelessWidget {
  const SosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final alert = appState.activeAlert;
        return Scaffold(
          appBar: AppBar(title: const Text('Emergency SOS')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (alert == null) const _ConfirmView() else _StatusView(alert: alert),
              if (appState.alerts.any((a) => !a.isActive)) ...[
                const SizedBox(height: 24),
                const Text('Alert history', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                for (final a in appState.alerts.where((a) => !a.isActive))
                  SafeCard(child: Text('${fmtTime(a.createdAt)} - ${a.source} - ${a.status}')),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Step 1: explain + press-and-hold. Nothing is sent by a simple tap.
class _ConfirmView extends StatefulWidget {
  const _ConfirmView();
  @override
  State<_ConfirmView> createState() => _ConfirmViewState();
}

class _ConfirmViewState extends State<_ConfirmView> with SingleTickerProviderStateMixin {
  late final AnimationController _hold =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) _activate();
        });
  bool _busy = false;

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  Future<void> _activate() async {
    if (_busy) return; // duplicate-submission guard (the state layer has one too)
    _busy = true;
    await appState.triggerSos(source: 'In-app');
    _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    final n = appState.contacts.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Send an emergency alert?',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      Text(n == 0
          ? 'You have no trusted contacts yet, so nobody would be notified.'
          : 'Your $n trusted contact${n == 1 ? "" : "s"} will be messaged.'),
      const SizedBox(height: 6),
      Text(appState.settings.shareLocationInSos
          ? 'Your location will be included if it is available.'
          : 'Your location will NOT be shared (change this in Safety & privacy).'),
      const SizedBox(height: 6),
      Text(appState.settings.escalationEnabled
          ? 'If nobody responds, a SIMULATED escalation is submitted. No real emergency service is contacted in this prototype.'
          : 'No emergency service will be contacted automatically.'),
      const SizedBox(height: 28),
      Center(
        child: Semantics(
          button: true,
          label: 'Press and hold for two seconds to send the emergency alert',
          onLongPress: _activate,
          child: GestureDetector(
            onTapDown: (_) => _hold.forward(),
            onTapUp: (_) => _hold.reset(),
            onTapCancel: () => _hold.reset(),
            child: AnimatedBuilder(
              animation: _hold,
              builder: (_, __) => SizedBox(
                width: 160,
                height: 160,
                child: Stack(alignment: Alignment.center, children: [
                  SizedBox(
                    width: 160,
                    height: 160,
                    child: CircularProgressIndicator(
                        value: _hold.value, strokeWidth: 8,
                        color: AppColors.sos, backgroundColor: Colors.white),
                  ),
                  Container(
                    width: 132,
                    height: 132,
                    decoration: const BoxDecoration(color: AppColors.sos, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: const Text('HOLD\nTO SEND',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 28),
      OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel, go back')),
    ]);
  }
}

/// Step 2: real delivery state, countdown, escalation, cancel.
class _StatusView extends StatelessWidget {
  final EmergencyAlert alert;
  const _StatusView({required this.alert});

  String _delivery(DeliveryStatus s) => switch (s) {
        DeliveryStatus.pending => 'Sending...',
        DeliveryStatus.sent => 'Sent (waiting for reply)',
        DeliveryStatus.failed => 'FAILED to send - try calling them',
        DeliveryStatus.acknowledged => 'Acknowledged',
      };

  Color _color(DeliveryStatus s) => switch (s) {
        DeliveryStatus.failed => AppColors.sos,
        DeliveryStatus.acknowledged => AppColors.ok,
        _ => AppColors.warn,
      };

  String _escalation() => switch (alert.escalation) {
        EscalationStatus.none => 'Waiting: ${alert.secondsLeft}s for a contact to respond',
        EscalationStatus.notAuthorized =>
          'No response. You have not enabled escalation, so no emergency service was contacted.',
        EscalationStatus.simulatedSubmitted =>
          'SIMULATION: escalation request submitted. This is NOT confirmation from any emergency service.',
        EscalationStatus.acknowledgedByContact => 'A contact acknowledged. No escalation needed.',
      };

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Alert active since ${fmtTime(alert.createdAt)}',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      Text('Started from: ${alert.source}'),
      const SizedBox(height: 16),
      if (alert.recipients.isEmpty)
        const SimBanner('No trusted contacts were notified because none are saved.'),
      for (final r in alert.recipients)
        SafeCard(
          child: Row(children: [
            Expanded(child: Text(r.contact.name, style: const TextStyle(fontWeight: FontWeight.w600))),
            StatusChip(_delivery(r.status), color: _color(r.status)),
          ]),
        ),
      SafeCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Location', style: TextStyle(fontWeight: FontWeight.w600)),
          Text(alert.locationShared
              ? 'Last known (not live): ${alert.lat!.toStringAsFixed(4)}, ${alert.lng!.toStringAsFixed(4)} at ${fmtTime(alert.locationAt!)}'
              : 'Not shared (disabled, denied or unavailable).'),
        ]),
      ),
      SafeCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Escalation', style: TextStyle(fontWeight: FontWeight.w600)),
          Text(_escalation()),
        ]),
      ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: () => appState.cancelAlert(alert),
        child: const Text("I'm safe - cancel alert"),
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: () => appState.simulateAcknowledgement(alert),
        child: const Text('Demo only: simulate a contact acknowledging'),
      ),
    ]);
  }
}
