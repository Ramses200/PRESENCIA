UNIVERSITÉ DE KINSHASA

FACULTÉ DES SCIENCES ET TECHNOLOGIES

Mention : Mathématiques, Statistiques et Informatique Filière : Informatique — L3 LMD

PRÉSENCIA

Application mobile de gestion et de suivi des présences des étudiants

SUJET DU PROJET

Conception et réalisation d’une application mobile de gestion et de suivi des présences des étudiants aux séances de cours : cas d’une promotion universitaire.

MEMBRES DU GROUPE

LUKISA LUKISA RAMSES

BITINI DIABA PETER

GABIA LUSAMBA GODELIVE

Année académique : ____________________


1. Présentation du projet

Présencia est une application mobile Android conçue pour faciliter la gestion et le suivi des présences des étudiants aux séances de cours. Elle permet à un enseignant de gérer la liste des étudiants d’une promotion, de créer des séances de cours, d’effectuer les appels et de consulter l’historique ainsi que les statistiques de présence.

2. Sujet du projet

Conception et réalisation d’une application mobile de gestion et de suivi des présences des étudiants aux séances de cours : cas d’une promotion universitaire.

3. Membres du groupe

1. LUKISA LUKISA RAMSES

2. BITINI DIABA PETER

3. GABIA LUSAMBA GODELIVE

4. Objectifs du projet

· Faciliter la gestion de la liste des étudiants d’une promotion.

· Organiser les séances de cours.

· Enregistrer les présences et les absences pendant chaque séance.

· Consulter l’historique des appels.

· Calculer et visualiser les statistiques de présence.

· Permettre l’utilisation de l’application sans connexion Internet.

5. Fonctionnalités principales

5.1 Gestion des étudiants

· Ajouter un étudiant.

· Consulter et rechercher un étudiant.

· Modifier les informations d’un étudiant.

· Supprimer un étudiant.

Les informations gérées comprennent notamment le matricule, le nom, le postnom, le prénom et la date d’inscription.

5.2 Gestion des séances

· Créer une séance de cours avec sa date et une description facultative.

· Consulter les séances enregistrées.

· Supprimer une séance.

5.3 Gestion des présences

· Sélectionner une séance.

· Marquer les étudiants comme présents ou absents.

· Enregistrer les résultats de l’appel.

5.4 Historique et statistiques

L’application permet de consulter les séances et les appels déjà enregistrés, ainsi que les statistiques de présence des étudiants.

6. Technologies utilisées

· Flutter : framework utilisé pour développer l’application mobile.

· Dart : langage de programmation.

· SQLite : système de gestion de base de données locale.

· sqflite : bibliothèque permettant d’utiliser SQLite dans Flutter.

· Provider : gestion de l’état de l’application.

7. Captures d’écran de l’application

7.1 Tableau de bord




7.2 Gestion des étudiants




7.3 Gestion des séances




7.4 Appel et enregistrement des présences



7.5 Historique




7.6 Statistiques



8. Installation et lancement du projet

8.1 Prérequis

· Flutter SDK installé et configuré.

· Android SDK disponible.

· Un téléphone Android avec le débogage USB activé ou un émulateur Android.

· Git, si le projet est récupéré depuis GitHub.

8.2 Récupération du projet

Si le projet est hébergé sur GitHub, ouvrir un terminal et exécuter :

git clone URL_DU_DEPOT

cd PRESENTIA

Remplacer URL_DU_DEPOT par l’adresse réelle du dépôt GitHub. Si le projet est déjà présent sur l’ordinateur, ouvrir directement un terminal à la racine du dossier PRESENTIA.

8.3 Installer les dépendances

flutter pub get

8.4 Vérifier la configuration Flutter

flutter doctor
8.5 Lancer l’application

Connecter le téléphone Android ou démarrer un émulateur, puis exécuter :

flutter devices

flutter run

8.6 Exécuter les tests et analyser le code

flutter analyze

flutter test

9. Génération de l’APK

Pour générer une version Android installable, exécuter :

flutter build apk --release

Le fichier APK est normalement généré dans le dossier :

build/app/outputs/flutter-apk/app-release.apk

10. Stockage des données et fonctionnement

Présencia utilise une base de données SQLite locale. Les informations des étudiants, des séances et des présences sont conservées sur l’appareil. L’application peut donc fonctionner sans connexion Internet. Dans sa version actuelle, elle est destinée à la gestion locale d’une promotion par un enseignant.

11. Organisation générale du code

· lib/models/ : modèles de données ;

· lib/viewmodels/ : logique de présentation et gestion de l’état ;

· lib/views/ : écrans et interfaces utilisateur ;

· lib/main.dart : point d’entrée de l’application.
