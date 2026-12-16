import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/constants.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../widgets/common.dart';
import '../tracking/report_detail_screen.dart';

/// Tous les signalements de l'appareil, avec filtre par statut (et par quartier si demandé).
class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key, this.neighborhoodId, this.title = 'Signalements enregistrés'});
  final int? neighborhoodId;
  final String title;

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  StatusGroup? _group;
  late Future<List<Report>> _future = _load();

  Future<List<Report>> _load() => repo.getReports(neighborhoodId: widget.neighborhoodId, group: _group);

  void _reload() => setState(() => _future = _load());

  Widget _chip(String label, StatusGroup? g) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _group == g,
        onSelected: (_) {
          _group = g;
          _reload();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), backgroundColor: AppColors.darkGreen),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip('Tous', null),
                  _chip('Nouveaux', StatusGroup.nouveau),
                  _chip('En cours', StatusGroup.enCours),
                  _chip('Résolus', StatusGroup.resolu),
                  _chip('Rejetés', StatusGroup.rejete),
                ],
              ),
            ),
          ),
          Expanded(
            child: AsyncBody<List<Report>>(
              future: _future,
              onRetry: _reload,
              builder: (context, reports) {
                if (reports.isEmpty) {
                  return const EmptyView(message: 'Aucun signalement pour ce filtre.');
                }
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final r in reports)
                      ReportCard(
                        report: r,
                        onTap: () async {
                          await Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => ReportDetailScreen(reportId: r.id!, adminMode: true),
                          ));
                          if (mounted) _reload();
                        },
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Liste des quartiers avec le nombre de signalements ; touchez pour voir les signalements.
class AdminByNeighborhoodScreen extends StatelessWidget {
  const AdminByNeighborhoodScreen({super.key});

  Future<(List<Neighborhood>, Map<int, int>)> _load() async =>
      (await repo.getNeighborhoods(), await repo.neighborhoodReportCounts());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Par quartier'), backgroundColor: AppColors.darkGreen),
      body: AsyncBody<(List<Neighborhood>, Map<int, int>)>(
        future: _load(),
        builder: (context, data) {
          if (data.$1.isEmpty) return const EmptyView(message: 'Aucun quartier enregistré.');
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final n in data.$1)
                AppCard(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => AdminReportsScreen(neighborhoodId: n.id, title: n.name),
                  )),
                  child: Row(
                    children: [
                      const Icon(Icons.location_city, color: AppColors.green),
                      const SizedBox(width: 12),
                      Expanded(child: Text(n.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                      Text('${data.$2[n.id] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Icon(Icons.chevron_right, color: AppColors.grey),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
