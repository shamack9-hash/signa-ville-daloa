import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../widgets/common.dart';

/// Écran « Sélection de catégorie » : renvoie la [Category] choisie.
class CategoryPickerScreen extends StatelessWidget {
  const CategoryPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choisir une catégorie')),
      body: AsyncBody<List<Category>>(
        future: repo.getCategories(),
        builder: (context, cats) {
          if (cats.isEmpty) return const EmptyView(message: 'Aucune catégorie disponible.');
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            itemCount: cats.length,
            itemBuilder: (context, i) {
              final c = cats[i];
              return AppCard(
                margin: EdgeInsets.zero,
                onTap: () => Navigator.of(context).pop(c),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(iconFor(c.icon), size: 40, color: AppColors.green),
                    const SizedBox(height: 8),
                    Text(c.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    if (c.description != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(c.description!,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: AppColors.grey)),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Écran « Sélection du quartier » : renvoie le [Neighborhood] choisi.
class NeighborhoodPickerScreen extends StatelessWidget {
  const NeighborhoodPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choisir un quartier')),
      body: AsyncBody<List<Neighborhood>>(
        future: repo.getNeighborhoods(),
        builder: (context, list) {
          if (list.isEmpty) {
            return const EmptyView(
              message: "Aucun quartier. Ajoutez-en dans Administration > Gérer les quartiers.",
              icon: Icons.location_off_outlined,
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const NoticeBanner(
                'Liste de démonstration modifiable. Ce n\'est pas une liste administrative officielle.',
              ),
              for (final n in list)
                AppCard(
                  onTap: () => Navigator.of(context).pop(n),
                  child: Row(
                    children: [
                      const Icon(Icons.location_city, color: AppColors.green),
                      const SizedBox(width: 12),
                      Expanded(child: Text(n.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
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
