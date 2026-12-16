import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Valeurs fixes de l'application.
class AppConstants {
  AppConstants._();

  static const String appName = 'SIGNA-VILLE Daloa';
  static const String slogan = 'Ma ville, ma responsabilité !';
  static const String appVersion = '1.0.0';
  static const String packageName = 'ci.daloa.signa_ville_daloa';

  static const String databaseName = 'signa_ville.db';
  static const int databaseVersion = 1;

  /// Point de DÉPART de la carte seulement. Jamais utilisé comme position d'un signalement.
  static const double mapStartLatitude = 6.877;
  static const double mapStartLongitude = -6.450;
  static const double mapStartZoom = 13;
  static const String osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  static const int maxPhotos = 4;
  static const int photoQuality = 70;

  static const String prefCurrentCitizenId = 'current_citizen_id';

  static const String localProfileNotice =
      "Ce profil est enregistré uniquement sur ce téléphone. Ce n'est pas un compte "
      "sécurisé et il n'est pas partagé avec d'autres téléphones.";

  static const String localReportNotice =
      'Enregistré sur ce téléphone. Non transmis à la mairie.';

  static const String adminDemoNotice =
      "MODE DÉMONSTRATION, NON SÉCURISÉ. Cet espace n'est protégé par aucun mot de passe. "
      'Une vraie authentification et de vraies autorisations nécessiteront un serveur '
      'sécurisé dans la version connectée.';
}

/// Groupe de couleur : rouge = nouveau, orange = en cours, vert = résolu.
enum StatusGroup { nouveau, enCours, resolu, rejete }

/// Les 8 statuts d'un signalement. [code] est enregistré dans SQLite : ne pas le modifier.
enum ReportStatus {
  nouveau('nouveau', 'Nouveau', StatusGroup.nouveau, Icons.fiber_new),
  enVerification('en_verification', 'En vérification', StatusGroup.enCours, Icons.search),
  valide('valide', 'Validé', StatusGroup.enCours, Icons.check_circle_outline),
  affecte('affecte', 'Affecté à un agent', StatusGroup.enCours, Icons.engineering),
  interventionEnCours('intervention_en_cours', 'Intervention en cours', StatusGroup.enCours, Icons.build),
  resolu('resolu', 'Résolu', StatusGroup.resolu, Icons.task_alt),
  cloture('cloture', 'Clôturé', StatusGroup.resolu, Icons.lock_outline),
  rejete('rejete', 'Rejeté', StatusGroup.rejete, Icons.cancel_outlined);

  const ReportStatus(this.code, this.label, this.group, this.icon);

  final String code;
  final String label;
  final StatusGroup group;
  final IconData icon;

  Color get color {
    switch (group) {
      case StatusGroup.nouveau:
        return AppColors.red;
      case StatusGroup.enCours:
        return AppColors.orange;
      case StatusGroup.resolu:
        return AppColors.green;
      case StatusGroup.rejete:
        return AppColors.grey;
    }
  }

  static ReportStatus fromCode(String? code) {
    return ReportStatus.values.firstWhere(
      (s) => s.code == code,
      orElse: () => ReportStatus.nouveau,
    );
  }
}

/// Synchronisation avec la mairie. En version 1, tout est « local ».
enum SyncStatus {
  local('local', 'Enregistré sur ce téléphone'),
  pendingSync('pending_sync', 'En attente de synchronisation'),
  synced('synced', 'Transmis à la mairie');

  const SyncStatus(this.code, this.label);

  final String code;
  final String label;

  static SyncStatus fromCode(String? code) {
    return SyncStatus.values.firstWhere(
      (s) => s.code == code,
      orElse: () => SyncStatus.local,
    );
  }
}
