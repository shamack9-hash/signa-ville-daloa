import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../widgets/common.dart';

/// Page publique « Nos quartiers » (liste modifiable, non officielle).
class NeighborhoodsScreen extends StatelessWidget {
  const NeighborhoodsScreen({super.key});

  Future<(List<Neighborhood>, Map<int, int>)> _load() async =>
      (await repo.getNeighborhoods(), await repo.neighborhoodReportCounts());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nos quartiers')),
      body: AsyncBody<(List<Neighborhood>, Map<int, int>)>(
        future: _load(),
        builder: (context, data) {
          final list = data.$1;
          final counts = data.$2;
          if (list.isEmpty) return const EmptyView(message: 'Aucun quartier enregistré.');
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const NoticeBanner(
                "Liste de démonstration, modifiable par l'administration. "
                "Elle n'est ni officielle ni exhaustive.",
              ),
              for (final n in list)
                AppCard(
                  child: Row(
                    children: [
                      const Icon(Icons.location_city, color: AppColors.green),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(n.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                      Text('${counts[n.id] ?? 0} signalement(s)',
                          style: const TextStyle(color: AppColors.grey, fontSize: 12.5)),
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
