import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/constants.dart';
import '../../widgets/common.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('À propos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(child: AppLogo(size: 110)),
          const SizedBox(height: 12),
          const Center(
            child: Text(AppConstants.appName, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ),
          const Center(
            child: Text(AppConstants.slogan, style: TextStyle(fontSize: 15, fontStyle: FontStyle.italic, color: AppColors.darkGreen)),
          ),
          const Center(child: Text('Version ${AppConstants.appVersion}', style: TextStyle(color: AppColors.grey))),
          const SizedBox(height: 20),
          const AppCard(
            child: Text(
              'SIGNA-VILLE Daloa permet aux habitants de Daloa de signaler les problèmes de leur quartier '
              '(routes, éclairage, déchets, eau, espaces verts, équipements, sécurité) et de suivre leur résolution, '
              'afin de contribuer à la propreté, à la sécurité et au cadre de vie.',
            ),
          ),
          const NoticeBanner(
            "Version 1 locale : les signalements sont enregistrés uniquement sur ce téléphone. "
            "Ils ne sont pas encore transmis à la mairie. Une future version connectée permettra "
            "la synchronisation avec la mairie.",
          ),
          const NoticeBanner(
            "Les quartiers affichés sont des données de démonstration modifiables, pas une liste officielle.",
          ),
          const AppCard(
            child: Text(
              'Vie privée : votre téléphone n\'est jamais affiché publiquement. La carte n\'affiche que le numéro, '
              'la catégorie, le quartier et le statut. Votre position GPS n\'est demandée que lorsque vous '
              'appuyez sur « Utiliser ma position ».',
            ),
          ),
          const AppCard(
            child: Text('Cartes : © OpenStreetMap contributors (openstreetmap.org/copyright).'),
          ),
        ],
      ),
    );
  }
}
