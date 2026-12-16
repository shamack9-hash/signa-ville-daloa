# Guide SIGNA-VILLE Daloa (étapes 7 à 10)

> Le code n'a pas été compilé par son auteur : la première construction de l'APK est le vrai test.
> Si une erreur apparaît, copiez-la et demandez de l'aide : c'est normal et rapide à corriger.

## Étape 7 : lancer sur émulateur (Windows 10)
À faire seulement si vous voulez installer Flutter (plusieurs Go à télécharger). Sinon, utilisez la méthode APK ci-dessous.
1. Installez Git, Flutter SDK (flutter.dev > Install > Windows) et Android Studio (avec « Android SDK » et un émulateur).
2. Ajoutez `flutter\bin` au PATH, puis dans PowerShell : `flutter doctor` et `flutter doctor --android-licenses` (répondre `y`).
3. Dans Android Studio : Device Manager > créer un appareil virtuel > le démarrer.
4. Dans le dossier du projet : suivez la section « Lancer en local » du README, puis `flutter run`.
Un émulateur demande un PC puissant (8 Go de RAM conseillés). Un vrai téléphone est plus léger.

## Étape 8 : APK sans câble USB
Méthode recommandée (rien à installer) : GitHub Actions, décrite dans le README.
Avec Flutter installé : `flutter build apk --release`, fichier dans `build\app\outputs\flutter-apk\app-release.apk`.
Envoi sur le téléphone : WhatsApp (envoyé à soi-même), Bluetooth, carte SD, Google Drive.
Sur le téléphone : ouvrir l'APK > autoriser « Installer des applications inconnues » pour l'application utilisée.

## Étape 9 : tester et corriger
Liste de test à cocher après installation :
- Inscription : champs vides refusés, profil créé.
- Signalement : catégorie + quartier + description (10 caractères min.) + GPS ou adresse obligatoires.
- Mode avion : créer un signalement fonctionne, la carte affiche un message de fond indisponible.
- GPS : refuser la permission affiche un message clair, l'adresse reste possible.
- Photos : 4 maximum, visibles dans le détail même après fermeture de l'application.
- Administration : charger les exemples, changer un statut, commenter, affecter un agent, voir la chronologie.
- Quartiers et catégories : ajouter, modifier, supprimer (catégorie utilisée = suppression refusée).

Erreurs fréquentes :
- `flutter pub get` échoue (conflit de versions) : lancez `flutter pub upgrade --major-versions`.
- Erreur de compilation sur `flutter_map` : gardez `flutter_map: ^7.0.2` ; ne passez pas à la version 8 sans adapter `map_screen.dart`.
- Build Android échoue (Gradle / compileSdk) : copiez le message complet, souvent corrigé en changeant la version d'un paquet.
- Carte grise : pas d'Internet, ou serveur OpenStreetMap limité. Usage léger seulement.
- Base corrompue après modification du schéma : désinstaller puis réinstaller l'application (ou augmenter `databaseVersion` et écrire une migration).

## Étape 10 : version connectée à la mairie
Ordre conseillé :
1. Serveur Laravel + PostgreSQL (hébergement gratuit pour tester, payant ensuite) avec API REST sécurisée (HTTPS).
2. Authentification réelle (Laravel Sanctum) : comptes citoyens, agents, administrateurs avec rôles et permissions côté serveur.
3. Dans l'application : créer `RemoteRepository` (même méthodes que `LocalRepository`) et un service de synchronisation :
   envoyer les signalements `sync_status = pending_sync`, puis les passer à `synced` après confirmation du serveur.
   Les photos sont envoyées à part (upload).
4. Remplacer l'espace administration de démonstration par une interface web pour la mairie (tableau de bord, affectation, statuts).
5. Ajouter les notifications (changement de statut) avec un service adapté.
6. Avant diffusion publique : politique de confidentialité, consentement pour la localisation, changement de fournisseur de tuiles de carte.
