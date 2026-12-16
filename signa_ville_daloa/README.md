# SIGNA-VILLE Daloa — « Ma ville, ma responsabilité ! »

Application Android (Flutter) de signalement citoyen. **Version 1 : 100 % locale**, sans serveur.
Les signalements sont enregistrés sur le téléphone (SQLite) et **ne sont pas transmis à la mairie**.

## Obtenir l'APK sans installer Flutter (recommandé : connexion limitée)
1. Créez un compte gratuit sur github.com, puis un **nouveau dépôt** (« New repository »), en **Public**.
2. Dans le dépôt : « Add file » > « Upload files », glissez **tout le contenu** du dossier décompressé
   (dont le dossier `.github`, caché : activez « Éléments masqués » dans l'Explorateur Windows).
   Si `.github` n'est pas envoyé : « Add file » > « Create new file », nom `.github/workflows/build-apk.yml`,
   et collez le contenu du fichier du même nom.
3. Onglet **Actions** > « Construire l'APK » > **Run workflow**. Attendez 5 à 10 minutes.
4. Ouvrez l'exécution terminée, section **Artifacts** : téléchargez `signa-ville-daloa-apk` (un .zip contenant `app-release.apk`).
5. Faites-le passer sur le téléphone (téléchargement direct depuis le téléphone, Bluetooth, WhatsApp, carte SD…),
   dézippez, ouvrez `app-release.apk` et autorisez « Installer des applications inconnues ».

## Lancer en local (Windows 10, Flutter installé)
```
flutter create --platforms android --org ci.daloa --project-name signa_ville_daloa ../scaffold
```
Copiez le dossier `../scaffold/android` dans ce projet, puis modifiez `android/app/src/main/AndroidManifest.xml` :
ajoutez avant `<application` les permissions INTERNET, ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION
(ou lancez `python tool/patch_manifest.py` si Python est installé). Ensuite :
```
flutter pub get
flutter analyze
flutter test
flutter run            # émulateur ou téléphone
flutter build apk --release
```
L'APK est dans `build/app/outputs/flutter-apk/app-release.apk`.

## Utilisation
- Premier lancement : inscription (profil local, sans mot de passe).
- Accueil : signaler, suivre, carte, quartiers, à propos. Icône bouclier : **administration de DÉMONSTRATION, non sécurisée**.
- Administration > « Charger des signalements fictifs » pour tester carte, statuts et statistiques.
- Logo : placez `logo.png` dans `assets/images/`.

## Limites de la version 1
- Pas de synchronisation, pas de comptes sécurisés, pas de notifications.
- L'espace administration n'est pas protégé : il faudra un serveur (Laravel + PostgreSQL) pour une vraie sécurité.
- La carte exige Internet pour les tuiles OpenStreetMap (usage léger uniquement).
- Les quartiers sont des données de démonstration, pas une liste officielle.

## Structure
`lib/core` (thème, constantes, utilitaires) · `lib/data` (modèles, SQLite, dépôt, services) ·
`lib/features` (écrans par fonctionnalité) · `lib/widgets` (composants) · `test` (tests de base).
Pour la version connectée : remplacer `LocalRepository` (lib/data/repository.dart) par un dépôt appelant une API REST,
et utiliser la colonne `sync_status` (local / pending_sync / synced).
