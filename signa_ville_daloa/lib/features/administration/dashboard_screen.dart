import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../widgets/common.dart';

class _DashData {
  _DashData(this.stats, this.byCategory, this.byNeighborhood);
  final ReportStats stats;
  final List<MapEntry<String, int>> byCategory;
  final List<MapEntry<String, int>> byNeighborhood;
}

/// Tableau de bord statistique (données de cet appareil uniquement).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<_DashData> _load() async =>
      _DashData(await repo.getStats(), await repo.categoryCounts(), await repo.neighborhoodCounts());

  Widget _bars(String title, List<MapEntry<String, int>> data) {
    var max = 0;
    for (final e in data) {
      if (e.value > max) max = e.value;
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          if (data.isEmpty) const Text('Aucune donnée.', style: TextStyle(color: AppColors.grey)),
          for (final e in data)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(e.key, style: const TextStyle(fontSize: 13))),
                      Text('${e.value}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: max == 0 ? 0 : e.value / max,
                    minHeight: 8,
                    color: AppColors.green,
                    backgroundColor: AppColors.lightGrey,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques'), backgroundColor: AppColors.darkGreen),
      body: AsyncBody<_DashData>(
        future: _load(),
        builder: (context, d) {
          final s = d.stats;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const NoticeBanner('Statistiques calculées uniquement à partir des données de ce téléphone.'),
              Row(
                children: [
                  Expanded(child: StatTile(label: 'Total', value: s.total, color: AppColors.darkGreen)),
                  const SizedBox(width: 8),
                  Expanded(child: StatTile(label: 'Nouveaux', value: s.nouveau, color: AppColors.red)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: StatTile(label: 'En cours', value: s.enCours, color: AppColors.orange)),
                  const SizedBox(width: 8),
                  Expanded(child: StatTile(label: 'Résolus / clôturés', value: s.resolu, color: AppColors.green)),
                  const SizedBox(width: 8),
                  Expanded(child: StatTile(label: 'Rejetés', value: s.rejete, color: AppColors.grey)),
                ],
              ),
              const SizedBox(height: 16),
              _bars('Par catégorie', d.byCategory),
              _bars('Par quartier', d.byNeighborhood),
            ],
          );
        },
      ),
    );
  }
}
