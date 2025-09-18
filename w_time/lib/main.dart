/*
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'models/employe.dart';
import 'models/profil.dart';
import 'theme/app_theme.dart';

import 'pages/login_page.dart'; // ✅ Supposons que le widget s'appelle `Login`
import 'pages/home_page.dart';
import 'pages/entrepriseinfo_page.dart';
import 'pages/demande_service_page.dart';
import 'pages/gestion_demande_page.dart'; // ✅ Fichier existe
import 'pages/admin_pointage_page.dart';
import 'pages/mes_demandes_pages.dart';
import 'pages/profil_empolye_page.dart';
import 'pages/gestion_profils_page.dart';
import 'pages/ajout_employe_page.dart';


import 'services/notification_service.dart'; // ✅ Service de notification

// ✅ Déclaration globale du service de notification
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

void main() async {
  // ✅ Initialise le service de notification avant runApp
  WidgetsFlutterBinding.ensureInitialized();
  await notificationService.init(); // ✅ Assure-toi que `notificationService` est défini dans notification_service.dart

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'W-Time Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(), // ✅ Utilise `Login`, pas `LoginScreen`

        '/home': (context) {
          final employe = ModalRoute.of(context)?.settings.arguments as Employe;
          return HomeScreen(employe: employe);
        },

        '/entreprise': (context) {
          final isAdmin = ModalRoute.of(context)?.settings.arguments as bool;
          return EntrepriseInfoPage(isAdmin: isAdmin);
        },

        '/admin_pointage': (context) => const AdminPointagePage(),

        // ✅ Correction: Utilise le bon nom de classe
        '/gestion_demandes': (context) => const GestionDemandePage(), // ← GestionDemandePage, pas GestionDemandesPage

        '/demande': (context) {
          final employe = ModalRoute.of(context)?.settings.arguments as Employe;
          return DemandeServicePage(employe: employe);
        },

        '/mes_demandes': (context) {
          final nomEmploye = ModalRoute.of(context)?.settings.arguments as String;
          return MesDemandesPage(nomEmploye: nomEmploye);
        },

        '/profil_employe': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return ProfilEmployePage(
            codePin: args['codePin'] as String,
            nom: args['nom'] as String,
            cin: args['cin'] as String?,
          );
        },


        '/ajout_employe': (context) => const AjoutEmployePage(),
        '/gestion_employes': (context) => const GestionEmployesPage(),
      },
    );
  }
}
*/
// main.dart

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'models/employe.dart';
import 'models/profil.dart';
import 'theme/app_theme.dart';

import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'pages/entrepriseinfo_page.dart';
import 'pages/demande_service_page.dart';
import 'pages/gestion_demande_page.dart';
import 'pages/admin_pointage_page.dart';
import 'pages/mes_demandes_pages.dart';
import 'pages/profil_empolye_page.dart';
import 'pages/gestion_profils_page.dart';
import 'pages/ajout_employe_page.dart';
import 'pages/gestion_employes_page.dart';

import 'services/notification_service.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await notificationService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'W-Time Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(), // ✅ Utilisez `Login`, pas `LoginScreen`

        '/home': (context) {
          final employe = ModalRoute.of(context)?.settings.arguments as Employe;
          return HomeScreen(employe: employe);
        },

        '/entreprise': (context) {
          final isAdmin = ModalRoute.of(context)?.settings.arguments as bool;
          return EntrepriseInfoPage(isAdmin: isAdmin);
        },

        '/admin_pointage': (context) => const AdminPointagePage(),

        '/gestion_demandes': (context) => const GestionDemandePage(),

        '/demande': (context) {
          final employe = ModalRoute.of(context)?.settings.arguments as Employe;
          return DemandeServicePage(employe: employe);
        },

        '/mes_demandes': (context) {
          final nomEmploye = ModalRoute.of(context)?.settings.arguments as String;
          return MesDemandesPage(nomEmploye: nomEmploye);
        },

        '/profil_employe': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
          return ProfilEmployePage(
            codePin: args['codePin'] as String,
            nom: args['nom'] as String,
            cin: args['cin'] as String?,
          );
        },

        '/gestion_profil': (context) => const GestEmployePages(),
        '/ajout_employe': (context) => const AjoutEmployePage(),
        '/gestion_employes': (context) => const GestionEmployesPage(),
      },
    );
  }
}