import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/constants.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../data/services.dart';
import '../../widgets/common.dart';
import '../about/about_screen.dart';
import '../administration/admin_home_screen.dart';
import '../map/map_screen.dart';
import '../neighborhoods/neighborhoods_screen.dart';
import '../profile/profile_screen.dart';
import '../reports/report_form_screen.dart';
import '../tracking/my_reports_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<ReportStats> _stats = repo.getStats();

  void _refresh() => setState(() => _stats = repo.getStats());

  Future<void> _go(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    if (mounted) _refresh();
  }

  Future<void> _openAdmin() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Espace administration'),
        content: const Text(AppConstants.adminDemoNotice),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Continuer (démo)')),
        ],
      ),
    );
    if (ok == true && mounted) _go(const AdminHomeScreen());
  }

  @override
  Widget build(BuildContext context) {
    final name = Session.citizen?.firstName ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            tooltip: 'Mon profil',
            icon: const Icon(Icons.person),
            onPressed: () => _go(const ProfileScreen()),
          ),
          IconButton(
            tooltip: 'Administration (démo)',
            icon: const Icon(Icons.admin_panel_settings),
            onPressed: _openAdmin,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.green, AppColors.darkGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const AppLogo(size: 72),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name.isEmpty ? 'Bonjour' : 'Bonjour, $name',
                          style: const TextStyle(color: AppColors.white, fontSize: 14)),
                      const Text(AppConstants.appName,
                          style: TextStyle(color: AppColors.white, fontSize: 21, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      const Text(AppConstants.slogan,
                          style: TextStyle(color: AppColors.white, fontSize: 13.5, fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FutureBuilder<ReportStats>(
            future: _stats,
            builder: (context, snap) {
              final s = snap.data;
              if (s == null || s.total == 0) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    Expanded(child: StatTile(label: 'Signalements', value: s.total, color: AppColors.darkGreen)),
                    const SizedBox(width: 8),
                    Expanded(child: StatTile(label: 'En cours', value: s.nouveau + s.enCours, color: AppColors.orange)),
                    const SizedBox(width: 8),
                    Expanded(child: StatTile(label: 'Résolus', value: s.resolu, color: AppColors.green)),
                  ],
                ),
              );
            },
          ),
          PrimaryButton(
            label: 'Signaler un problème',
            icon: Icons.add_a_photo,
            onPressed: () => _go(const ReportFormScreen()),
          ),
          const SizedBox(height: 16),
          MenuButton(icon: Icons.list_alt, label: 'Suivre mes signalements', onTap: () => _go(const MyReportsScreen())),
          MenuButton(icon: Icons.map, label: 'Carte des signalements', onTap: () => _go(const MapScreen())),
          MenuButton(icon: Icons.location_city, label: 'Nos quartiers', onTap: () => _go(const NeighborhoodsScreen())),
          MenuButton(icon: Icons.info_outline, label: 'À propos', onTap: () => _go(const AboutScreen())),
        ],
      ),
    );
  }
}
