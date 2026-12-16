import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../data/services.dart';
import '../../widgets/common.dart';
import '../home/home_screen.dart';
import '../reports/pickers.dart';

void _goHome(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const HomeScreen()),
    (route) => false,
  );
}

/// Inscription (nouveau profil) ou identification locale (profil existant).
class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppConstants.appName),
          bottom: const TabBar(
            indicatorColor: AppColors.white,
            labelColor: AppColors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [Tab(text: 'Inscription'), Tab(text: 'Déjà inscrit')],
          ),
        ),
        body: const TabBarView(children: [_RegisterTab(), _ExistingTab()]),
      ),
    );
  }
}

class _RegisterTab extends StatefulWidget {
  const _RegisterTab();

  @override
  State<_RegisterTab> createState() => _RegisterTabState();
}

class _RegisterTabState extends State<_RegisterTab> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  Neighborhood? _neighborhood;
  String? _neighborhoodError;
  bool _saving = false;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _phone.dispose();
    super.dispose();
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

  Future<void> _submit() async {
    final valid = _formKey.currentState!.validate();
    setState(() => _neighborhoodError = _neighborhood == null ? 'Choisissez votre quartier.' : null);
    if (!valid || _neighborhood == null) return;
    setState(() => _saving = true);
    try {
      final phone = _phone.text.trim();
      final citizen = await repo.createCitizen(
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        phone: phone.isEmpty ? null : phone,
        neighborhoodId: _neighborhood!.id,
      );
      await Session.signIn(citizen);
      if (!mounted) return;
      _goHome(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, friendlyError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Center(child: AppLogo(size: 90)),
        const SizedBox(height: 12),
        const Center(child: Text(AppConstants.slogan, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
        const SizedBox(height: 16),
        const NoticeBanner(AppConstants.localProfileNotice),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _first,
                textCapitalization: TextCapitalization.words,
                decoration: AppTheme.inputDecoration('Prénom'),
                validator: (v) => Validators.name(v, 'Le prénom'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _last,
                textCapitalization: TextCapitalization.words,
                decoration: AppTheme.inputDecoration('Nom'),
                validator: (v) => Validators.name(v, 'Le nom'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: AppTheme.inputDecoration('Téléphone (facultatif)', hint: 'Jamais affiché publiquement'),
                validator: Validators.phone,
              ),
              const SizedBox(height: 12),
              SelectTile(
                label: 'Quartier',
                value: _neighborhood?.name,
                icon: Icons.location_city,
                onTap: _pickNeighborhood,
                errorText: _neighborhoodError,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(label: 'Créer mon profil', icon: Icons.person_add, loading: _saving, onPressed: _submit),
      ],
    );
  }
}

class _ExistingTab extends StatefulWidget {
  const _ExistingTab();

  @override
  State<_ExistingTab> createState() => _ExistingTabState();
}

class _ExistingTabState extends State<_ExistingTab> {
  late final Future<List<Citizen>> _future = repo.getCitizens();

  Future<void> _choose(Citizen c) async {
    try {
      await Session.signIn(c);
      if (!mounted) return;
      _goHome(context);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AsyncBody<List<Citizen>>(
      future: _future,
      builder: (context, citizens) {
        if (citizens.isEmpty) {
          return const EmptyView(
            message: "Aucun profil sur ce téléphone.\nUtilisez l'onglet « Inscription ».",
            icon: Icons.person_off_outlined,
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const NoticeBanner(
              "Identification locale : aucun mot de passe. Touchez votre nom pour continuer. "
              'Les profils ne sont visibles que sur ce téléphone.',
            ),
            for (final c in citizens)
              AppCard(
                onTap: () => _choose(c),
                child: Row(
                  children: [
                    const CircleAvatar(backgroundColor: AppColors.green, child: Icon(Icons.person, color: AppColors.white)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('Inscrit le ${formatDate(c.createdAt)}', style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
