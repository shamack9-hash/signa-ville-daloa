import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../widgets/common.dart';

/// Ajouter, modifier ou supprimer des quartiers.
class ManageNeighborhoodsScreen extends StatefulWidget {
  const ManageNeighborhoodsScreen({super.key});

  @override
  State<ManageNeighborhoodsScreen> createState() => _ManageNeighborhoodsScreenState();
}

class _ManageNeighborhoodsScreenState extends State<ManageNeighborhoodsScreen> {
  late Future<List<Neighborhood>> _future = repo.getNeighborhoods();

  void _reload() => setState(() => _future = repo.getNeighborhoods());

  Future<void> _edit([Neighborhood? n]) async {
    final controller = TextEditingController(text: n?.name ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(n == null ? 'Nouveau quartier' : 'Modifier le quartier'),
        content: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.words,
          decoration: AppTheme.inputDecoration('Nom du quartier'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Enregistrer')),
        ],
      ),
    );
    final name = controller.text.trim();
    controller.dispose();
    if (ok != true) return;
    if (name.length < 2) {
      if (mounted) showSnack(context, 'Le nom du quartier est trop court.', error: true);
      return;
    }
    try {
      if (n == null) {
        await repo.addNeighborhood(name);
      } else {
        await repo.updateNeighborhood(n.id!, name);
      }
      if (mounted) _reload();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    }
  }

  Future<void> _delete(Neighborhood n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Supprimer « ${n.name} » ?'),
        content: const Text('Les signalements existants seront conservés avec « Quartier non précisé ».'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await repo.deleteNeighborhood(n.id!);
      if (mounted) _reload();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gérer les quartiers'), backgroundColor: AppColors.darkGreen),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: AsyncBody<List<Neighborhood>>(
        future: _future,
        onRetry: _reload,
        builder: (context, list) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            const NoticeBanner(
              'Les noms « Démo » sont des exemples, pas une liste officielle. Modifiez-les librement.',
            ),
            for (final n in list)
              AppCard(
                child: Row(
                  children: [
                    const Icon(Icons.location_city, color: AppColors.green),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          if (n.isDemo) const Text('Démo', style: TextStyle(fontSize: 12, color: AppColors.orange)),
                        ],
                      ),
                    ),
                    IconButton(tooltip: 'Modifier', icon: const Icon(Icons.edit), onPressed: () => _edit(n)),
                    IconButton(
                      tooltip: 'Supprimer',
                      icon: const Icon(Icons.delete, color: AppColors.red),
                      onPressed: () => _delete(n),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
