import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../widgets/common.dart';
import 'timeline_screen.dart';

class _DetailData {
  _DetailData(this.report, this.photos, this.history);
  final Report report;
  final List<String> photos;
  final List<ReportHistory> history;
}

/// Détail d'un signalement. Avec [adminMode], affiche les actions de démonstration.
class ReportDetailScreen extends StatefulWidget {
  const ReportDetailScreen({super.key, required this.reportId, this.adminMode = false});
  final int reportId;
  final bool adminMode;

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  late Future<_DetailData> _future = _load();

  Future<_DetailData> _load() async {
    final r = await repo.getReport(widget.reportId);
    if (r == null) throw AppException('Ce signalement est introuvable.');
    final photos = await repo.getPhotos(widget.reportId);
    final history = await repo.getHistory(widget.reportId);
    return _DetailData(r, photos, history);
  }

  void _reload() => setState(() => _future = _load());

  Future<String?> _askText(String title, {required bool mandatory, String hint = ''}) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: AppTheme.inputDecoration('Commentaire', hint: hint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Annuler')),
          TextButton(
            onPressed: () {
              if (mandatory && controller.text.trim().isEmpty) return;
              Navigator.pop(c, controller.text.trim());
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      if (mounted) {
        showSnack(context, 'Modification enregistrée.');
        _reload();
      }
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    }
  }

  Future<void> _changeStatus(Report r) async {
    final status = await showModalBottomSheet<ReportStatus>(
      context: context,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Nouveau statut', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            for (final s in ReportStatus.values)
              ListTile(
                leading: Icon(s.icon, color: s.color),
                title: Text(s.label),
                trailing: s == r.status ? const Icon(Icons.check, color: AppColors.green) : null,
                onTap: () => Navigator.pop(c, s),
              ),
          ],
        ),
      ),
    );
    if (status == null || status == r.status) return;
    final comment = await _askText('Commentaire (facultatif)', mandatory: false);
    if (comment == null) return;
    await _run(() => repo.updateStatus(reportId: r.id!, newStatus: status, comment: comment));
  }

  Future<void> _addComment(Report r) async {
    final comment = await _askText('Commentaire administratif', mandatory: true);
    if (comment == null || comment.isEmpty) return;
    await _run(() => repo.addComment(r.id!, comment));
  }

  Future<void> _assign(Report r) async {
    final agents = await repo.getAgents();
    if (!mounted) return;
    final agent = await showModalBottomSheet<Agent>(
      context: context,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Affecter à un agent (fictif)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            for (final a in agents)
              ListTile(
                leading: const Icon(Icons.engineering, color: AppColors.orange),
                title: Text(a.fullName),
                subtitle: Text(a.department ?? ''),
                onTap: () => Navigator.pop(c, a),
              ),
          ],
        ),
      ),
    );
    if (agent == null) return;
    await _run(() => repo.updateStatus(
          reportId: r.id!,
          newStatus: ReportStatus.affecte,
          agentId: agent.id,
          comment: 'Affecté à ${agent.fullName} (agent fictif, ${agent.department ?? 'service'}).',
        ));
  }

  void _showPhoto(String path) {
    showDialog<void>(
      context: context,
      builder: (c) => Dialog(
        child: InteractiveViewer(
          child: Image.file(File(path), errorBuilder: (c, e, s) => const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Photo introuvable.'),
              )),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détail du signalement')),
      body: AsyncBody<_DetailData>(
        future: _future,
        onRetry: _reload,
        builder: (context, d) {
          final r = d.report;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (r.isDemo) const NoticeBanner('Signalement FICTIF créé pour la démonstration.'),
              NoticeBanner(
                r.syncStatus == SyncStatus.synced
                    ? r.syncStatus.label
                    : '${r.syncStatus.label}. ${r.syncStatus == SyncStatus.local ? 'Non transmis à la mairie.' : ''}',
                color: r.syncStatus == SyncStatus.synced ? AppColors.green : AppColors.orange,
                icon: r.syncStatus == SyncStatus.synced ? Icons.cloud_done : Icons.phone_android,
              ),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(r.reportNumber,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                        StatusBadge(r.status),
                      ],
                    ),
                    const Divider(height: 24),
                    InfoRow('Catégorie', r.categoryName ?? ''),
                    InfoRow('Quartier', r.neighborhoodName ?? 'Non précisé'),
                    InfoRow('Date', formatDateTime(r.createdAt)),
                    InfoRow('Description', r.description),
                    if (r.addressDetails != null) InfoRow('Adresse / repère', r.addressDetails!),
                    InfoRow(
                      'Localisation GPS',
                      r.hasLocation
                          ? '${r.latitude!.toStringAsFixed(5)}, ${r.longitude!.toStringAsFixed(5)}'
                          : 'Localisation non renseignée',
                    ),
                    if (r.agentName != null) InfoRow('Agent affecté (fictif)', r.agentName!),
                  ],
                ),
              ),
              if (d.photos.isNotEmpty) ...[
                const Text('Photos', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 110,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final p in d.photos)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: GestureDetector(onTap: () => _showPhoto(p), child: PhotoThumb(path: p, size: 110)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              SecondaryButton(
                label: 'Voir le suivi chronologique',
                icon: Icons.timeline,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => TimelineScreen(reportId: r.id!, reportNumber: r.reportNumber)),
                ),
              ),
              if (widget.adminMode) ...[
                const SizedBox(height: 24),
                const NoticeBanner(AppConstants.adminDemoNotice, color: AppColors.red, icon: Icons.warning_amber),
                PrimaryButton(label: 'Modifier le statut', icon: Icons.edit, onPressed: () => _changeStatus(r)),
                const SizedBox(height: 10),
                SecondaryButton(label: 'Ajouter un commentaire', icon: Icons.comment, onPressed: () => _addComment(r)),
                const SizedBox(height: 10),
                SecondaryButton(label: 'Affecter à un agent (fictif)', icon: Icons.engineering, onPressed: () => _assign(r)),
              ],
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}
