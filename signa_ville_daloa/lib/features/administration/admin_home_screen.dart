import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../data/repository.dart';
import '../../widgets/common.dart';
import 'admin_reports_screen.dart';
import 'dashboard_screen.dart';
import 'manage_categories_screen.dart';
import 'manage_neighborhoods_screen.dart';

/// Espace administration DE DÉMONSTRATION (aucune sécurité réelle).
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _seed(BuildContext context) async {
    try {
      await repo.seedDemoReports();
      if (context.mounted) showSnack(context, 'Signalements fictifs chargés.');
    } catch (e) {
      if (context.mounted) showSnack(context, friendlyError(e), error: true);
    }
  }

  Future<void> _clear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Supprimer les données fictives ?'),
        content: const Text('Seuls les signalements fictifs seront supprimés. Vos vrais signalements sont conservés.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await repo.clearDemoReports();
      if (context.mounted) showSnack(context, 'Données fictives supprimées.');
    } catch (e) {
      if (context.mounted) showSnack(context, friendlyError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Administration (démo)'), backgroundColor: AppColors.darkGreen),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const NoticeBanner(AppConstants.adminDemoNotice, color: AppColors.red, icon: Icons.warning_amber),
          MenuButton(icon: Icons.inbox, label: 'Signalements enregistrés', onTap: () => _open(context, const AdminReportsScreen())),
          MenuButton(icon: Icons.location_city, label: 'Signalements par quartier', onTap: () => _open(context, const AdminByNeighborhoodScreen())),
          MenuButton(icon: Icons.bar_chart, label: 'Tableau de bord statistique', onTap: () => _open(context, const DashboardScreen())),
          MenuButton(icon: Icons.category, label: 'Gérer les catégories', onTap: () => _open(context, const ManageCategoriesScreen())),
          MenuButton(icon: Icons.edit_location_alt, label: 'Gérer les quartiers', onTap: () => _open(context, const ManageNeighborhoodsScreen())),
          const SizedBox(height: 12),
          const Text('Mode démonstration', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          const Text('Ajoutez des signalements fictifs pour tester la carte, les statuts et les statistiques.',
              style: TextStyle(color: AppColors.grey)),
          const SizedBox(height: 10),
          SecondaryButton(label: 'Charger des signalements fictifs', icon: Icons.science, onPressed: () => _seed(context)),
          const SizedBox(height: 10),
          SecondaryButton(label: 'Supprimer les données fictives', icon: Icons.delete_sweep, onPressed: () => _clear(context)),
        ],
      ),
    );
  }
}
