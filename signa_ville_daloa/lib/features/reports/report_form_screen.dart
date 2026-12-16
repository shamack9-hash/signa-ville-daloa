import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../data/services.dart';
import '../../widgets/common.dart';
import 'pickers.dart';

/// Formulaire de création d'un signalement (fonctionne sans Internet).
class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({super.key});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _address = TextEditingController();
  final DateTime _openedAt = DateTime.now();

  Category? _category;
  Neighborhood? _neighborhood;
  double? _lat;
  double? _lng;
  final List<String> _photos = [];

  String? _categoryError;
  String? _neighborhoodError;
  String? _locationError;
  bool _locating = false;
  bool _saving = false;

  @override
  void dispose() {
    _description.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final c = await Navigator.of(context).push<Category>(
      MaterialPageRoute(builder: (_) => const CategoryPickerScreen()),
    );
    if (c != null) setState(() {
      _category = c;
      _categoryError = null;
    });
  }

  Future<void> _pickNeighborhood() async {
    final n = await Navigator.of(context).push<Neighborhood>(
      MaterialPageRoute(builder: (_) => const NeighborhoodPickerScreen()),
    );
    if (n != null) setState(() {
      _neighborhood = n;
      _neighborhoodError = null;
    });
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    try {
      final pos = await LocationService().currentPosition();
      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _locationError = null;
      });
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState!.validate();
    final hasLocation = _lat != null && _lng != null;
    final hasAddress = _address.text.trim().isNotEmpty;
    setState(() {
      _categoryError = _category == null ? 'Choisissez une catégorie.' : null;
      _neighborhoodError = _neighborhood == null ? 'Choisissez un quartier.' : null;
      _locationError = (!hasLocation && !hasAddress)
          ? "Indiquez la position GPS ou une adresse / un repère."
          : null;
    });
    if (!valid || _category == null || _neighborhood == null || (!hasLocation && !hasAddress)) {
      showSnack(context, 'Veuillez corriger les champs signalés.', error: true);
      return;
    }
    final citizenId = Session.citizen?.id;
    if (citizenId == null) {
      showSnack(context, 'Aucun profil actif. Reconnectez-vous.', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final report = await repo.createReport(
        citizenId: citizenId,
        categoryId: _category!.id!,
        neighborhoodId: _neighborhood!.id!,
        description: _description.text,
        addressDetails: _address.text,
        latitude: _lat,
        longitude: _lng,
        photoPaths: _photos,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (c) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: AppColors.green, size: 48),
          title: const Text('Signalement enregistré'),
          content: Text('Numéro : ${report.reportNumber}\n\n${AppConstants.localReportNotice}'),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, friendlyError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Signaler un problème')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const NoticeBanner(
            'Le signalement est enregistré sur ce téléphone, même sans Internet. '
            "Il n'est pas encore transmis à la mairie.",
          ),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectTile(
                  label: 'Catégorie du problème',
                  value: _category?.name,
                  icon: _category == null ? Icons.category : iconFor(_category!.icon),
                  onTap: _pickCategory,
                  errorText: _categoryError,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: AppTheme.inputDecoration('Description détaillée', hint: 'Que se passe-t-il ?'),
                  validator: Validators.description,
                ),
                const SizedBox(height: 12),
                SelectTile(
                  label: 'Quartier',
                  value: _neighborhood?.name,
                  icon: Icons.location_city,
                  onTap: _pickNeighborhood,
                  errorText: _neighborhoodError,
                ),
                const SizedBox(height: 12),
                _locationSection(),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _address,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: AppTheme.inputDecoration('Adresse ou repère (facultatif si GPS)',
                      hint: 'Ex. : en face du marché'),
                ),
                const SizedBox(height: 16),
                PhotoPickerField(
                  photos: _photos,
                  onChanged: () => setState(() {}),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 18, color: AppColors.grey),
                    const SizedBox(width: 8),
                    Text('Date et heure automatiques : ${formatDateTime(_openedAt.toIso8601String())}',
                        style: const TextStyle(color: AppColors.grey, fontSize: 12.5)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(label: 'Envoyer le signalement', icon: Icons.send, loading: _saving, onPressed: _submit),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _locationSection() {
    final has = _lat != null && _lng != null;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _locationError != null ? AppColors.red : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(has ? Icons.gps_fixed : Icons.gps_not_fixed, color: has ? AppColors.green : AppColors.grey),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  has
                      ? 'Position : ${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}'
                      : 'Localisation non renseignée',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: has ? 'Actualiser ma position' : 'Utiliser ma position',
            icon: Icons.my_location,
            onPressed: _locating ? null : _locate,
          ),
          if (_locating)
            const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
          if (_locationError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_locationError!, style: const TextStyle(color: AppColors.red, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

/// Composant « Ajout de photos » : appareil photo ou galerie, 4 photos maximum.
/// Les photos sont copiées dans le dossier permanent de l'application.
class PhotoPickerField extends StatefulWidget {
  const PhotoPickerField({super.key, required this.photos, required this.onChanged});
  final List<String> photos; // liste modifiée directement
  final VoidCallback onChanged;

  @override
  State<PhotoPickerField> createState() => _PhotoPickerFieldState();
}

class _PhotoPickerFieldState extends State<PhotoPickerField> {
  final _service = PhotoService();
  bool _busy = false;

  Future<void> _add(ImageSource source) async {
    setState(() => _busy = true);
    try {
      final path = await _service.pickAndSave(source);
      if (path != null) {
        widget.photos.add(path);
        widget.onChanged();
      }
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(String path) async {
    widget.photos.remove(path);
    await _service.delete(path);
    widget.onChanged();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final full = widget.photos.length >= AppConstants.maxPhotos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Photos (${widget.photos.length}/${AppConstants.maxPhotos}, facultatif)',
            style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        if (widget.photos.isNotEmpty)
          SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final p in widget.photos)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(File(p), width: 90, height: 90, fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => Container(width: 90, height: 90, color: AppColors.lightGrey)),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: InkWell(
                            onTap: () => _remove(p),
                            child: const CircleAvatar(
                              radius: 12,
                              backgroundColor: AppColors.red,
                              child: Icon(Icons.close, size: 16, color: AppColors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        if (widget.photos.isNotEmpty) const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: (_busy || full) ? null : () => _add(ImageSource.camera),
                icon: const Icon(Icons.photo_camera),
                label: const Text('Photo'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: (_busy || full) ? null : () => _add(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Galerie'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
