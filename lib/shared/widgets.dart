import 'package:flutter/material.dart';
import '../app/theme.dart';

/// White rounded card, optionally tappable. Used everywhere for consistency.
class SafeCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  const SafeCard({super.key, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const StatusChip(this.label, {super.key, this.color = AppColors.navy});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

/// Small, discreet SOS entry point. 48dp minimum touch target; it only OPENS
/// the confirmation screen, it never sends anything by itself.
class SosChip extends StatelessWidget {
  const SosChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Emergency SOS. Opens the emergency confirmation screen.',
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Material(
          color: AppColors.sos.withValues(alpha: 0.10),
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => Navigator.pushNamed(context, '/sos'),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 48, minWidth: 48),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.warning_amber_rounded,
                      color: AppColors.sos, size: 20),
                  SizedBox(width: 6),
                  Text('Emergency SOS',
                      style: TextStyle(
                          color: AppColors.sos,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SimBanner extends StatelessWidget {
  final String text;
  const SimBanner(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.warn.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text,
            style: const TextStyle(color: AppColors.warn, fontSize: 13)),
      );
}

String fmtTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
