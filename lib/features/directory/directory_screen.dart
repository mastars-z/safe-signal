import 'package:flutter/material.dart';
import '../../core/app_state.dart';
import '../../core/models.dart';
import '../../shared/widgets.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});
  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  String _query = '';
  ServiceCategory? _category;

  @override
  Widget build(BuildContext context) {
    final results = appState.services.where((s) {
      final q = _query.toLowerCase();
      final matches = q.isEmpty ||
          s.title.toLowerCase().contains(q) ||
          s.orgName.toLowerCase().contains(q) ||
          s.description.toLowerCase().contains(q);
      return matches && (_category == null || s.category == _category);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Support services'),
        actions: const [SosChip()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: const InputDecoration(
                hintText: 'Search services', prefixIcon: Icon(Icons.search)),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                ),
                for (final c in ServiceCategory.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c.label),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No services match your search.')),
            ),
          for (final s in results)
            SafeCard(
              onTap: () => Navigator.pushNamed(context, '/service', arguments: s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.title,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(s.orgName, style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, children: [
                    StatusChip(s.category.label),
                    if (s.verified) const StatusChip('Verified'),
                    if (s.requiresIdentity) const StatusChip('Needs your details'),
                  ]),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
