import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../widgets/common.dart';

/// Ajouter, modifier ou supprimer des catégories de problèmes.
class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> {
  late Future<List<Category>> _future = repo.getCategories();

  void _reload() => setState(() => _future = repo.getCategories());

  Future<void> _edit([Category? c]) async {
    final name = TextEditingController(text: c?.name ?? '');
    final desc = TextEditingController(text: c?.description ?? '');
    var icon = c?.icon ?? 'other';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(c == null ? 'Nouvelle catégorie' : 'Modifier la catégorie'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(controller: name, decoration: AppTheme.inputDecoration('Nom')),
                const SizedBox(height: 10),
                TextField(controller: desc, maxLines: 2, decoration: AppTheme.inputDecoration('Description')),
                const SizedBox(height: 12),
                const Text('Icône', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in categoryIcons.entries)
                      InkWell(
                        onTap: () => setDialog(() => icon = e.key),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: icon == e.key ? AppColors.green.withValues(alpha: 0.2) : AppColors.lightGrey,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: icon == e.key ? AppColors.green : AppColors.border),
                          ),
                          child: Icon(e.value, color: AppColors.green),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Enregistrer')),
          ],
        ),
      ),
    );
    final nameText = name.text.trim();
    final descText = desc.text.trim();
    name.dispose();
    desc.dispose();
    if (ok != true) return;
    if (nameText.length < 2) {
      if (mounted) showSnack(context, 'Le nom de la catégorie est trop court.', error: true);
      return;
    }
    try {
      if (c == null) {
        await repo.addCategory(nameText, descText.isEmpty ? null : descText, icon);
      } else {
        await repo.updateCategory(c.id!, nameText, descText.isEmpty ? null : descText, icon);
      }
      if (mounted) _reload();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    }
  }

  Future<void> _delete(Category c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Supprimer « ${c.name} » ?'),
        content: const Text("Impossible si des signalements utilisent cette catégorie."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await repo.deleteCategory(c.id!);
      if (mounted) _reload();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gérer les catégories'), backgroundColor: AppColors.darkGreen),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: AsyncBody<List<Category>>(
        future: _future,
        onRetry: _reload,
        builder: (context, list) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            for (final c in list)
              AppCard(
                child: Row(
                  children: [
                    Icon(iconFor(c.icon), color: AppColors.green, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          if (c.description != null)
                            Text(c.description!,
                                maxLines: 2, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                        ],
                      ),
                    ),
                    IconButton(tooltip: 'Modifier', icon: const Icon(Icons.edit), onPressed: () => _edit(c)),
                    IconButton(
                      tooltip: 'Supprimer',
                      icon: const Icon(Icons.delete, color: AppColors.red),
                      onPressed: () => _delete(c),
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
