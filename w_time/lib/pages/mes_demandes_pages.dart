/*

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/demande.dart';
import '../services/database_helper.dart';

class MesDemandesPage extends StatefulWidget {
  final String nomEmploye;

  const MesDemandesPage({Key? key, required this.nomEmploye}) : super(key: key);

  @override
  _MesDemandesPageState createState() => _MesDemandesPageState();
}

class _MesDemandesPageState extends State<MesDemandesPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Future<List<Demande>> _demandes;

  @override
  void initState() {
    super.initState();
    _demandes = _dbHelper.getDemandesByNom(widget.nomEmploye);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mes Demandes")),
      body: FutureBuilder<List<Demande>>(
        future: _demandes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucune demande envoyée."));
          }
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (ctx, i) {
              final d = snapshot.data![i];
              return Card(
                margin: const EdgeInsets.all(8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${d.type} - ${d.sujet}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("Soumise le : ${DateFormat('dd/MM/yyyy HH:mm').format(d.dateSoumission)}"),
                      const SizedBox(height: 8),
                      Text(d.message),
                      const SizedBox(height: 8),
                      Text("Statut : ${d.statut}", style: TextStyle(color: _getColor(d.statut))),
                      if (d.justification != null) ...[
                        const SizedBox(height: 4),
                        Text("Justification : ${d.justification}", style: const TextStyle(fontStyle: FontStyle.italic)),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getColor(String statut) {
    switch (statut) {
      case 'acceptee':
        return Colors.green;
      case 'refusee':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}

 */
// lib/screens/mes_demandes_page.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/demande.dart';
import '../services/database_helper.dart';

class MesDemandesPage extends StatefulWidget {
  final String nomEmploye;

  const MesDemandesPage({Key? key, required this.nomEmploye}) : super(key: key);

  @override
  _MesDemandesPageState createState() => _MesDemandesPageState();
}

class _MesDemandesPageState extends State<MesDemandesPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Future<List<Demande>> _demandes;

  @override
  void initState() {
    super.initState();
    _demandes = _dbHelper.getDemandesByNom(widget.nomEmploye);
  }

  // Fonction pour supprimer une demande
  Future<void> _supprimerDemande(Demande demande) async {
    if (demande.statut != 'en_attente') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vous ne pouvez supprimer que les demandes en attente.")),
      );
      return;
    }

    final confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmer la suppression"),
        content: const Text("Êtes-vous sûr de vouloir supprimer cette demande ?"),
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
        await _dbHelper.deleteDemande(demande.id!);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Demande supprimée avec succès")),
        );
        // Rafraîchir la liste
        setState(() {
          _demandes = _dbHelper.getDemandesByNom(widget.nomEmploye);
        });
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
      appBar: AppBar(title: const Text("Mes Demandes")),
      body: FutureBuilder<List<Demande>>(
        future: _demandes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucune demande envoyée."));
          }
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (ctx, i) {
              final d = snapshot.data![i];
              return Card(
                margin: const EdgeInsets.all(8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${d.type} - ${d.sujet}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("Soumise le : ${DateFormat('dd/MM/yyyy HH:mm').format(d.dateSoumission)}"),
                      const SizedBox(height: 8),
                      Text(d.message),
                      const SizedBox(height: 8),
                      Text("Statut : ${d.statut}", style: TextStyle(color: _getColor(d.statut))),
                      if (d.justification != null) ...[
                        const SizedBox(height: 4),
                        Text("Justification : ${d.justification}", style: const TextStyle(fontStyle: FontStyle.italic)),
                      ],
                      const SizedBox(height: 8),
                      // Bouton de suppression, visible seulement si la demande est en attente
                      if (d.statut == 'en_attente')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => _supprimerDemande(d),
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
      ),
    );
  }

  Color _getColor(String statut) {
    switch (statut) {
      case 'acceptee':
        return Colors.green;
      case 'refusee':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}