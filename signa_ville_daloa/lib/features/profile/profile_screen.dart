import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../data/repository.dart';
import '../../data/services.dart';
import '../../widgets/common.dart';
import '../authentication/auth_screen.dart';
import '../tracking/my_reports_screen.dart';

/// Profil du citoyen actif. Le téléphone n'est visible que par son propriétaire.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<(String?, int)> _load() async {
    final c = Session.citizen;
    if (c == null) return (null, 0);
    final nbs = await repo.getNeighborhoods();
    final match = nbs.where((n) => n.id == c.neighborhoodId);
    final reports = await repo.getReports(citizenId: c.id);
    return (match.isEmpty ? null : match.first.name, reports.length);
  }

  Future<void> _signOut(BuildContext context) async {
    await Session.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Session.citizen;
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: c == null
          ? const EmptyView(message: 'Aucun profil actif.')
          : AsyncBody<(String?, int)>(
              future: _load(),
              builder: (context, data) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Center(
                    child: CircleAvatar(
                      radius: 44,
                      backgroundColor: AppColors.green,
                      child: Icon(Icons.person, size: 52, color: AppColors.white),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const NoticeBanner(AppConstants.localProfileNotice),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InfoRow('Nom et prénom', '${c.lastName} ${c.firstName}'),
                        InfoRow('Téléphone', c.phone ?? 'Non renseigné'),
                        InfoRow('Quartier', data.$1 ?? 'Non précisé'),
                        InfoRow("Date d'inscription", formatDate(c.createdAt)),
                      ],
                    ),
                  ),
                  SecondaryButton(
                    label: 'Mes signalements (${data.$2})',
                    icon: Icons.list_alt,
                    onPressed: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const MyReportsScreen())),
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: 'Changer de profil',
                    icon: Icons.switch_account,
                    onPressed: () => _signOut(context),
                  ),
                ],
              ),
            ),
    );
  }
}
