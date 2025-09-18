// lib/screens/gestion_employes_page.dart

import 'package:flutter/material.dart';
import '../models/employe.dart';
import '../models/profil.dart';
import '../services/database_helper.dart';
import '../services/api_service.dart'; // Pour envoyer la requête au serveur

class GestEmployePages extends StatefulWidget {
  const GestEmployePages({Key? key}) : super(key: key);

  @override
  _GestEmployePagesState createState() => _GestEmployePagesState();
}

class _GestEmployePagesState extends State<GestEmployePages> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final ApiService _apiService = ApiService();
  late Future<List<Employe>> _employes;

  @override
  void initState() {
    super.initState();
    _employes = _dbHelper.getAllEmployes();
  }

  // Fonction pour supprimer un employé
  Future<void> _supprimerEmploye(Employe employe) async {
    final confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmer la suppression"),
        content: Text("Êtes-vous sûr de vouloir supprimer ${employe.nom} ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        // ✅ 1. Envoyer la requête de suppression au serveur Flask
        final success = await _apiService.deleteEmploye(employe.codePin);
        if (success) {
          // ✅ 2. Supprimer localement en utilisant le codePin
          await _dbHelper.deleteEmployeByCodePin(employe.codePin);
          // ✅ 3. Mise à jour de l'interface
          setState(() {
            _employes = _dbHelper.getAllEmployes();
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Employé supprimé avec succès")),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Échec de la suppression sur le serveur")),
          );
        }
      } on Exception catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur lors de la suppression : $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gérer les Employés")),
      body: FutureBuilder<List<Employe>>(
        future: _employes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucun employé."));
          }
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (ctx, i) {
              final employe = snapshot.data![i];
              return FutureBuilder<Profil?>(
                future: _dbHelper.getProfilByCodePin(employe.codePin),
                builder: (context, profilSnapshot) {
                  if (profilSnapshot.connectionState == ConnectionState.waiting) {
                    return const ListTile(
                      title: Text("Chargement..."),
                    );
                  }
                  final profil = profilSnapshot.data;
                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            employe.nom,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text("CIN: ${employe.cin ?? 'Non renseigné'}"),
                          if (profil != null) ...[
                            const SizedBox(height: 4),
                            Text("Prénom: ${profil.prenom ?? 'Non renseigné'}"),
                            const SizedBox(height: 4),
                            Text("Poste: ${profil.poste ?? 'Non renseigné'}"),
                          ],
                          const SizedBox(height: 8),
                          // ✅ Bouton de suppression
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => _supprimerEmploye(employe),
                                child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}