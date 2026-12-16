import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_colors.dart';

/// Erreur dont le message est déjà lisible par l'utilisateur (en français).
class AppException implements Exception {
  AppException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Transforme n'importe quelle erreur en message compréhensible.
String friendlyError(Object? error) {
  if (error is AppException) return error.message;
  return 'Une erreur est survenue. Veuillez réessayer.';
}

String formatDateTime(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return '';
  return DateFormat("dd/MM/yyyy 'à' HH:mm", 'fr_FR').format(d);
}

String formatDate(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return '';
  return DateFormat('dd/MM/yyyy', 'fr_FR').format(d);
}

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.red : AppColors.darkGreen,
    ));
}

/// Vérifications des formulaires (messages en français).
class Validators {
  Validators._();

  static String? name(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label est obligatoire.';
    if (v.trim().length < 2) return '$label est trop court.';
    return null;
  }

  /// Téléphone facultatif : vide = accepté.
  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final digits = v.replaceAll(RegExp(r'[\s.\-]'), '');
    if (!RegExp(r'^(\+?225)?\d{8,10}$').hasMatch(digits)) {
      return 'Numéro invalide. Exemple : 07 00 00 00 00';
    }
    return null;
  }

  static String? description(String? v) {
    if (v == null || v.trim().isEmpty) return 'La description est obligatoire.';
    if (v.trim().length < 10) return 'Décrivez le problème en au moins 10 caractères.';
    return null;
  }
}

/// Icônes disponibles pour les catégories (clé enregistrée en base -> icône).
const Map<String, IconData> categoryIcons = {
  'road': Icons.add_road,
  'light': Icons.lightbulb_outline,
  'trash': Icons.delete_outline,
  'water': Icons.water_drop_outlined,
  'tree': Icons.park_outlined,
  'building': Icons.account_balance_outlined,
  'warning': Icons.warning_amber_rounded,
  'other': Icons.help_outline,
  'flood': Icons.flood_outlined,
  'electric': Icons.electrical_services,
  'school': Icons.school_outlined,
  'market': Icons.storefront_outlined,
  'health': Icons.local_hospital_outlined,
  'traffic': Icons.traffic_outlined,
};

IconData iconFor(String? key) => categoryIcons[key] ?? Icons.help_outline;
