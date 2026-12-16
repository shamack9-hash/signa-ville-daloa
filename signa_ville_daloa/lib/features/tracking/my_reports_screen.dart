import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../data/services.dart';
import '../../widgets/common.dart';
import 'report_detail_screen.dart';

/// Liste des signalements du citoyen actif.
class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  late Future<List<Report>> _future = _load();

  Future<List<Report>> _load() async {
    final id = Session.citizen?.id;
    if (id == null) return [];
    return repo.getReports(citizenId: id);
  }

  Future<void> _open(Report r) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReportDetailScreen(reportId: r.id!)));
    if (mounted) setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes signalements')),
      body: AsyncBody<List<Report>>(
        future: _future,
        onRetry: () => setState(() => _future = _load()),
        builder: (context, reports) {
          if (reports.isEmpty) {
            return const EmptyView(
              message: "Vous n'avez pas encore de signalement.\nRevenez à l'accueil pour en créer un.",
              icon: Icons.assignment_outlined,
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const NoticeBanner(AppConstants.localReportNotice),
              for (final r in reports) ReportCard(report: r, onTap: () => _open(r)),
            ],
          );
        },
      ),
    );
  }
}
