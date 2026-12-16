import '../core/constants.dart';

/// Données de démonstration. Les quartiers ne constituent PAS une liste officielle.
class DemoReport {
  const DemoReport(this.catIndex, this.nbIndex, this.description, this.status,
      this.lat, this.lng, this.daysAgo);
  final int catIndex;
  final int nbIndex;
  final String description;
  final ReportStatus status;
  final double? lat;
  final double? lng;
  final int daysAgo;
}

class DemoData {
  DemoData._();

  static const List<String> neighborhoods = [
    'Commerce', 'Tazibouo', 'Kennedy', 'Lobia', 'Orly', 'Abattoir', 'Garage', 'Marais',
  ];

  /// [nom, description, clé d'icône]
  static const List<List<String>> categories = [
    ['Voirie et routes', 'Nids-de-poule, routes dégradées, caniveaux cassés.', 'road'],
    ['Éclairage public', 'Lampadaires en panne, rues non éclairées.', 'light'],
    ['Déchets et assainissement', 'Dépôts sauvages, poubelles débordantes, eaux stagnantes.', 'trash'],
    ['Eau et réseaux', "Fuites d'eau, canalisations endommagées.", 'water'],
    ['Espaces verts', 'Arbres dangereux, espaces publics dégradés.', 'tree'],
    ['Équipements publics', 'Marchés, écoles, bâtiments et installations publics dégradés.', 'building'],
    ['Environnement et sécurité', 'Inondations, obstacles dangereux, nuisances.', 'warning'],
    ['Autres problèmes', 'Tout autre problème dans votre quartier.', 'other'],
  ];

  /// Agents FICTIFS [prénom, nom, service].
  static const List<List<String>> agents = [
    ['Agent', 'fictif n°1', 'Voirie'],
    ['Agent', 'fictif n°2', 'Éclairage'],
    ['Agent', 'fictif n°3', 'Propreté'],
    ['Agent', 'fictif n°4', 'Eau et réseaux'],
  ];

  /// Signalements FICTIFS (y compris leurs coordonnées) pour tester l'application.
  static const List<DemoReport> reports = [
    DemoReport(0, 0, 'Nid-de-poule profond sur la chaussée (exemple fictif).', ReportStatus.nouveau, 6.8790, -6.4480, 1),
    DemoReport(1, 1, 'Lampadaire en panne depuis plusieurs jours (exemple fictif).', ReportStatus.enVerification, null, null, 3),
    DemoReport(2, 2, 'Dépôt sauvage de déchets au bord de la route (exemple fictif).', ReportStatus.interventionEnCours, 6.8725, -6.4560, 5),
    DemoReport(3, 3, "Fuite d'eau importante sur la canalisation (exemple fictif).", ReportStatus.resolu, 6.8830, -6.4420, 9),
    DemoReport(4, 4, 'Arbre penché pouvant tomber sur la route (exemple fictif).', ReportStatus.valide, 6.8700, -6.4400, 4),
    DemoReport(5, 5, 'Toiture dégradée dans un bâtiment public (exemple fictif).', ReportStatus.affecte, null, null, 7),
    DemoReport(6, 6, 'Eau stagnante après la pluie devant les habitations (exemple fictif).', ReportStatus.nouveau, 6.8760, -6.4610, 0),
    DemoReport(7, 7, 'Signalement hors sujet (exemple fictif).', ReportStatus.rejete, null, null, 12),
  ];
}
