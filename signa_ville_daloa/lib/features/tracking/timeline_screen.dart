import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../data/repository.dart';
import '../../widgets/common.dart';

/// Suivi chronologique d'un signalement.
class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key, required this.reportId, required this.reportNumber});
  final int reportId;
  final String reportNumber;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Suivi chronologique')),
      body: AsyncBody<List<ReportHistory>>(
        future: repo.getHistory(reportId),
        builder: (context, entries) {
          if (entries.isEmpty) return const EmptyView(message: 'Aucun historique pour ce signalement.');
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(reportNumber, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TimelineView(entries: entries),
            ],
          );
        },
      ),
    );
  }
}
