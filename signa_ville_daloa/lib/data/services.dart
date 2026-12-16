import 'dart:io';

import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../core/utils.dart';
import 'models.dart';
import 'repository.dart';

/// Profil citoyen actif sur ce téléphone (identification locale, sans mot de passe).
class Session {
  Session._();

  static Citizen? citizen;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(AppConstants.prefCurrentCitizenId);
    citizen = id == null ? null : await repo.getCitizen(id);
  }

  static Future<void> signIn(Citizen c) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefCurrentCitizenId, c.id!);
    citizen = c;
  }

  static Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefCurrentCitizenId);
    citizen = null;
  }
}

/// Position GPS. La permission est demandée seulement quand on appuie sur le bouton.
class LocationService {
  Future<Position> currentPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw AppException('Le GPS est désactivé. Activez la localisation du téléphone puis réessayez.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw AppException("Autorisation de localisation refusée. Vous pouvez indiquer l'adresse à la place.");
    }
    if (permission == LocationPermission.deniedForever) {
      throw AppException(
          "La localisation est bloquée. Autorisez-la dans Paramètres > Applications > SIGNA-VILLE Daloa > Autorisations.");
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 25),
        ),
      );
    } catch (_) {
      throw AppException("Position introuvable. Placez-vous à l'air libre et réessayez.");
    }
  }
}

/// Photos : copiées dans le dossier persistant de l'application.
class PhotoService {
  final ImagePicker _picker = ImagePicker();

  /// Retourne le chemin de la copie permanente, ou null si l'utilisateur annule.
  Future<String?> pickAndSave(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: AppConstants.photoQuality,
        maxWidth: 1600,
      );
      if (picked == null) return null;
      final dir = await getApplicationDocumentsDirectory();
      final photosDir = Directory(p.join(dir.path, 'photos'));
      if (!await photosDir.exists()) await photosDir.create(recursive: true);
      final ext = p.extension(picked.path).isEmpty ? '.jpg' : p.extension(picked.path);
      final dest = p.join(photosDir.path, 'photo_${DateTime.now().microsecondsSinceEpoch}$ext');
      await File(picked.path).copy(dest);
      return dest;
    } catch (_) {
      throw AppException("Impossible d'ajouter la photo. Vérifiez les autorisations de l'application.");
    }
  }

  Future<void> delete(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // Sans importance : la photo n'était pas encore liée à un signalement.
    }
  }
}
