

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import '../models/employe.dart';
import '../models/profil.dart';
import '../services/database_helper.dart';
import 'ajout_employe_page.dart';

class GestionEmployesPage extends StatefulWidget {
  const GestionEmployesPage({Key? key}) : super(key: key);

  @override
  _GestionEmployesPageState createState() => _GestionEmployesPageState();
}

class _GestionEmployesPageState extends State<GestionEmployesPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Future<List<Profil>> _profils;

  @override
  void initState() {
    super.initState();
    _profils = _dbHelper.getAllProfils();
  }

  Future<void> _modifier(Profil profil) async {
    final TextEditingController prenomController = TextEditingController(text: profil.prenom ?? '');
    final TextEditingController telephoneController = TextEditingController(text: profil.telephone ?? '');
    final TextEditingController typeContratController = TextEditingController(text: profil.typeContrat ?? '');
    final TextEditingController posteController = TextEditingController(text: profil.poste ?? '');

    final result = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Modifier le profil"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: prenomController, decoration: const InputDecoration(labelText: "Prénom")),
            const SizedBox(height: 8),
            TextField(controller: telephoneController, decoration: const InputDecoration(labelText: "Téléphone")),
            const SizedBox(height: 8),
            TextField(controller: typeContratController, decoration: const InputDecoration(labelText: "Type de contrat")),
            const SizedBox(height: 8),
            TextField(controller: posteController, decoration: const InputDecoration(labelText: "Poste")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, null), child: const Text("Annuler")),
          TextButton(
            onPressed: () {
              final updated = profil.copyWith(
                prenom: prenomController.text.trim(),
                telephone: telephoneController.text.trim(),
                typeContrat: typeContratController.text.trim(),
                poste: posteController.text.trim(),
              );
              Navigator.pop(ctx, updated);
            },
            child: const Text("Enregistrer"),
          ),
        ],
      ),
    );

    if (result != null) {
      await _dbHelper.updateProfil(result as Profil);
      setState(() {
        _profils = _dbHelper.getAllProfils();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profil modifié")),
      );
    }
  }

  Future<void> _supprimer(String codePin) async {
    final confirmed = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer le profil ?"),
        content: const Text("Cette action est irréversible."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Non")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Oui")),
        ],
      ),
    );

    if (confirmed == true) {
      await _dbHelper.deleteProfil(codePin);
      setState(() {
        _profils = _dbHelper.getAllProfils();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profil supprimé")),
      );
    }
  }

  Future<void> _exporterEnCSV() async {
    final profils = await _profils;
    final csv = <String>[];
    csv.add('Nom,Prenom,CIN,Telephone,Type de contrat,Poste,Adresse,Date de naissance');

    for (var profil in profils) {
      final employe = await _dbHelper.getEmployeByCodePin(profil.codePin);
      csv.add([
        employe?.nom ?? '',
        profil.prenom ?? '',
        employe?.cin ?? '',
        profil.telephone ?? '',
        profil.typeContrat ?? '',
        profil.poste ?? '',
        profil.adresse ?? '',
        profil.dateNaissance ?? '',
      ].join(','));
    }

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/profils_employes.csv');
    await file.writeAsString(csv.join('\n'));

    await OpenFile.open(file.path);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Export CSV terminé")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gérer les Profils"),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _exporterEnCSV,
            tooltip: "Exporter en CSV",
          ),
        ],
      ),
      body: FutureBuilder<List<Profil>>(
        future: _profils,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucun profil disponible"));
          }
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (ctx, i) {
              final profil = snapshot.data![i];
              return FutureBuilder<Employe?>(
                future: _dbHelper.getEmployeByCodePin(profil.codePin),
                builder: (ctx, empSnapshot) {
                  final employe = empSnapshot.data;
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(child: Text(employe?.nom[0] ?? 'U')),
                      title: Text(employe?.nom ?? 'Inconnu'),
                      subtitle: Text("CIN: ${employe?.cin ?? 'N/A'} | ${profil.poste ?? 'Poste inconnu'}"),
                      trailing: Wrap(
                        spacing: 8, // ✅ Bon espacement
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _modifier(profil),
                            tooltip: "Modifier",
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _supprimer(profil.codePin),
                            tooltip: "Supprimer",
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
      // ✅ Bouton flottant pour ajouter un employé
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        tooltip: "Ajouter un employé",
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AjoutEmployePage()),
          ).then((_) {
            // Rafraîchir la liste après retour
            setState(() {
              _profils = _dbHelper.getAllProfils();
            });
          });
        },
      ),
    );
  }
}