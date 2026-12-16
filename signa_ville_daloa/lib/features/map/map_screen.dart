import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/app_colors.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../data/services.dart';
import '../../widgets/common.dart';
import '../tracking/report_detail_screen.dart';

/// Carte OpenStreetMap des signalements (rouge / orange / vert).
/// La carte publique n'affiche que : numéro, catégorie, quartier, statut.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<Report> _reports = [];
  List<Category> _categories = [];
  StatusGroup? _group;
  int? _categoryId;
  bool _loading = true;
  String? _error;
  bool _tileError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final cats = await repo.getCategories();
      final reports = await repo.getReports(categoryId: _categoryId, group: _group);
      if (!mounted) return;
      setState(() {
        _categories = cats;
        _reports = reports;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = friendlyError(e);
        _loading = false;
      });
    }
  }

  String get _categoryLabel {
    if (_categoryId == null) return 'Toutes les catégories';
    final c = _categories.where((c) => c.id == _categoryId);
    return c.isEmpty ? 'Catégorie' : c.first.name;
  }

  Future<void> _pickCategory() async {
    final id = await showModalBottomSheet<int>(
      context: context,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.apps),
              title: const Text('Toutes les catégories'),
              onTap: () => Navigator.pop(c, 0),
            ),
            for (final cat in _categories)
              ListTile(
                leading: Icon(iconFor(cat.icon), color: AppColors.green),
                title: Text(cat.name),
                onTap: () => Navigator.pop(c, cat.id),
              ),
          ],
        ),
      ),
    );
    if (id == null) return;
    setState(() => _categoryId = id == 0 ? null : id);
    _load();
  }

  void _showReport(Report r) {
    final canOpen = r.citizenId != null && r.citizenId == Session.citizen?.id;
    showModalBottomSheet<void>(
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.reportNumber, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(r.categoryName ?? ''),
              Text(r.neighborhoodName ?? 'Quartier non précisé', style: const TextStyle(color: AppColors.grey)),
              const SizedBox(height: 8),
              StatusBadge(r.status),
              const SizedBox(height: 12),
              if (canOpen)
                PrimaryButton(
                  label: 'Voir le détail',
                  icon: Icons.visibility,
                  onPressed: () {
                    Navigator.pop(c);
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReportDetailScreen(reportId: r.id!)));
                  },
                )
              else
                const Text(
                  "Pour protéger la vie privée, les détails ne sont visibles que par l'auteur du signalement.",
                  style: TextStyle(fontSize: 12.5, color: AppColors.grey),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _groupChip(String label, StatusGroup? g, Color? color) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        avatar: color == null ? null : Icon(Icons.circle, size: 12, color: color),
        selected: _group == g,
        onSelected: (_) {
          setState(() => _group = g);
          _load();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Carte des signalements')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErrorView(message: _error!, onRetry: () {
                  setState(() => _loading = true);
                  _load();
                })
              : _buildMap(),
    );
  }

  Widget _buildMap() {
    final located = _reports.where((r) => r.hasLocation).toList();
    final missing = _reports.length - located.length;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _groupChip('Tous', null, null),
                _groupChip('Nouveaux', StatusGroup.nouveau, AppColors.red),
                _groupChip('En cours', StatusGroup.enCours, AppColors.orange),
                _groupChip('Résolus', StatusGroup.resolu, AppColors.green),
                _groupChip('Rejetés', StatusGroup.rejete, AppColors.grey),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ActionChip(
              avatar: const Icon(Icons.filter_list, size: 18),
              label: Text(_categoryLabel),
              onPressed: _pickCategory,
            ),
          ),
        ),
        if (_tileError)
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: NoticeBanner(
              "Fond de carte indisponible (pas d'Internet ?). Les signalements restent affichés par leurs positions.",
            ),
          ),
        if (missing > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: NoticeBanner(
              '$missing signalement(s) sans localisation GPS ne figurent pas sur la carte.',
              icon: Icons.location_off,
            ),
          ),
        Expanded(
          child: Stack(
            children: [
              FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(AppConstants.mapStartLatitude, AppConstants.mapStartLongitude),
                  initialZoom: AppConstants.mapStartZoom,
                ),
                children: [
                  TileLayer(
                    urlTemplate: AppConstants.osmTileUrl,
                    userAgentPackageName: AppConstants.packageName,
                    errorTileCallback: (tile, error, stackTrace) {
                      if (_tileError) return;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted && !_tileError) setState(() => _tileError = true);
                      });
                    },
                  ),
                  MarkerLayer(
                    markers: [
                      for (final r in located)
                        Marker(
                          point: LatLng(r.latitude!, r.longitude!),
                          width: 44,
                          height: 44,
                          alignment: Alignment.topCenter,
                          child: GestureDetector(
                            onTap: () => _showReport(r),
                            child: Icon(Icons.location_on, size: 44, color: r.status.color),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              // Attribution OpenStreetMap (obligatoire)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  color: Colors.white70,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: const Text('© OpenStreetMap contributors', style: TextStyle(fontSize: 11)),
                ),
              ),
              if (located.isEmpty)
                const Positioned(
                  left: 12,
                  right: 12,
                  top: 12,
                  child: NoticeBanner('Aucun signalement géolocalisé à afficher.'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
