/*

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as path;
import '../models/demande.dart';
import '../services/database_helper.dart';

class GestionDemandesPage extends StatefulWidget {
  const GestionDemandesPage({Key? key}) : super(key: key);

  @override
  _GestionDemandesPageState createState() => _GestionDemandesPageState();
}

class _GestionDemandesPageState extends State<GestionDemandesPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Future<List<Demande>> _demandes;

  @override
  void initState() {
    super.initState();
    _demandes = _dbHelper.getAllDemandes();
  }

  Future<void> _repondre(Demande demande) async {
    final TextEditingController justificationController = TextEditingController();

    final result = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Répondre à la demande"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Demande de : ${demande.nomEmploye}"),
            const SizedBox(height: 12),
            TextField(
              controller: justificationController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Justification (obligatoire)",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'annuler'),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'refuser'),
            child: const Text("Refuser", style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'accepter'),
            child: const Text("Accepter", style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );

    if (result == 'annuler') return;

    final String statut = result == 'accepter' ? 'acceptee' : 'refusee';
    final String justification = justificationController.text.trim();

    if (justification.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("La justification est obligatoire")),
      );
      return;
    }

    final updated = demande.copyWith(statut: statut, justification: justification);
    await _dbHelper.updateDemande(updated);

    setState(() {
      _demandes = _dbHelper.getAllDemandes();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Demande ${statut == 'acceptee' ? 'acceptée' : 'refusée'}")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gérer les Demandes")),
      body: FutureBuilder<List<Demande>>(
        future: _demandes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucune demande"));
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
                      Text("De : ${d.nomEmploye} (${d.cinEmploye ?? 'N/A'})"),
                      if (d.dateDebut != null)
                        Text("Du ${DateFormat('dd/MM/yyyy').format(d.dateDebut!)} au ${DateFormat('dd/MM/yyyy').format(d.dateFin!)}"),
                      const SizedBox(height: 8),
                      Text(d.message),
                      if (d.fichierPath != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text("📎 Fichier joint : ${path.basename(d.fichierPath!)}"),
                            TextButton(
                              onPressed: () {
                                OpenFile.open(d.fichierPath!);
                              },
                              child: const Text("Ouvrir"),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text("Statut : ${d.statut}", style: TextStyle(color: _getColor(d.statut))),
                      if (d.justification != null) ...[
                        const SizedBox(height: 4),
                        Text("Justification : ${d.justification}", style: const TextStyle(fontStyle: FontStyle.italic)),
                      ],
                      if (d.statut == 'en_attente')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => _repondre(d),
                              child: const Text("Répondre"),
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
      case 'acceptee': return Colors.green;
      case 'refusee': return Colors.red;
      default: return Colors.orange;
    }
  }
}

 */
// lib/screens/gestion_demande_page.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as path;
import '../models/demande.dart';
import '../services/database_helper.dart';

class GestionDemandePage extends StatefulWidget {
  const GestionDemandePage({Key? key}) : super(key: key);

  @override
  _GestionDemandePageState createState() => _GestionDemandePageState();
}

class _GestionDemandePageState extends State<GestionDemandePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Future<List<Demande>> _demandes;

  @override
  void initState() {
    super.initState();
    _demandes = _dbHelper.getAllDemandes();
  }

  Future<void> _repondre(Demande demande) async {
    final TextEditingController justificationController = TextEditingController();

    String? actionChoisie; // 'accepter' ou 'refuser'
    String justification = "";

    final result = await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Répondre à la demande"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Demande de : ${demande.nomEmploye}"),
                const SizedBox(height: 12),
                TextField(
                  controller: justificationController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: "Justification",
                    // ✅ Affiche un message d'erreur uniquement si "Refuser" est choisi et que le champ est vide
                    errorText: actionChoisie == 'refuser' && justification.trim().isEmpty
                        ? "La justification est obligatoire pour un refus"
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setStateDialog(() {
                      justification = value;
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Annuler"),
              ),
              TextButton(
                onPressed: () {
                  // ✅ Validation : le champ est obligatoire seulement pour "Refuser"
                  if (justification.trim().isNotEmpty) {
                    Navigator.pop(ctx, 'refuser');
                  }
                },
                child: const Text("Refuser", style: TextStyle(color: Colors.red)),
              ),
              TextButton(
                onPressed: () {
                  // ✅ Pour "Accepter", aucune justification n'est requise
                  Navigator.pop(ctx, 'accepter');
                },
                child: const Text("Accepter", style: TextStyle(color: Colors.green)),
              ),
            ],
          );
        },
      ),
    );

    // Si l'utilisateur annule
    if (result == null) return;

    actionChoisie = result;
    justification = justificationController.text.trim();

    // ✅ Détermine le statut
    final String statut = actionChoisie == 'accepter' ? 'acceptee' : 'refusee';

    // ✅ Crée la demande mise à jour
    final updated = demande.copyWith(statut: statut, justification: justification);

    // ✅ Enregistre dans la base de données
    await _dbHelper.updateDemande(updated);

    // ✅ Rafraîchit l'interface
    setState(() {
      _demandes = _dbHelper.getAllDemandes();
    });

    // ✅ Affiche un message de confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          actionChoisie == 'accepter'
              ? "Demande acceptée avec succès"
              : "Demande refusée avec succès",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gérer les Demandes")),
      body: FutureBuilder<List<Demande>>(
        future: _demandes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucune demande"));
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
                      Text("De : ${d.nomEmploye} (${d.cinEmploye ?? 'N/A'})"),
                      if (d.dateDebut != null)
                        Text("Du ${DateFormat('dd/MM/yyyy').format(d.dateDebut!)} au ${DateFormat('dd/MM/yyyy').format(d.dateFin!)}"),
                      const SizedBox(height: 8),
                      Text(d.message),
                      if (d.fichierPath != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "📎 Fichier joint : ${path.basename(d.fichierPath!)}",
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                final result = await OpenFile.open(d.fichierPath!);
                                if (result.type != ResultType.done) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Impossible d'ouvrir le fichier : ${result.message}")),
                                  );
                                }
                              },
                              child: const Text("Ouvrir"),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text("Statut : ${d.statut}", style: TextStyle(color: _getColor(d.statut))),
                      if (d.justification != null) ...[
                        const SizedBox(height: 4),
                        Text("Justification : ${d.justification}", style: const TextStyle(fontStyle: FontStyle.italic)),
                      ],
                      if (d.statut == 'en_attente')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => _repondre(d),
                              child: const Text("Répondre"),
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