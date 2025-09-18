// lib/screens/demande_service.dart

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'dart:io';
import '../models/employe.dart';
import '../models/demande.dart';
import '../services/database_helper.dart';
import '../services/notification_service.dart'; // ✅ Assure-toi que ce fichier existe

class DemandeServicePage extends StatefulWidget {
  final Employe employe;

  const DemandeServicePage({Key? key, required this.employe}) : super(key: key);

  @override
  _DemandeServicePageState createState() => _DemandeServicePageState();
}

class _DemandeServicePageState extends State<DemandeServicePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final NotificationService notificationService = NotificationService(); // ✅ Instanciation manquante
  final TextEditingController _sujetController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _dateDebutController = TextEditingController();
  final TextEditingController _dateFinController = TextEditingController();

  DateTime _dateDebut = DateTime.now();
  DateTime _dateFin = DateTime.now().add(const Duration(days: 1));

  List<String> _types = ['Congé', 'Certificat Médical', 'Démission', 'Autre'];
  String _typeSelectionne = 'Congé';

  File? _fichierSelectionne;

  final ImagePicker _picker = ImagePicker();

  bool _isLoading = false;

  Future<void> _selectDate(bool isDebut) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isDebut ? _dateDebut : _dateFin,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isDebut) {
          _dateDebut = picked;
          _dateDebutController.text = DateFormat('yyyy-MM-dd').format(picked);
        } else {
          _dateFin = picked;
          _dateFinController.text = DateFormat('yyyy-MM-dd').format(picked);
        }
      });
    }
  }

  Future<void> _choisirFichier() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _fichierSelectionne = File(pickedFile.path);
      });
    }
  }

  Future<void> _envoyerDemande() async {
    final sujet = _sujetController.text.trim();
    final message = _messageController.text.trim();

    if (sujet.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sujet et message sont obligatoires")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // ✅ Correction: Utilise 'widget.employe.cin' et 'nom'
    final demande = Demande(
      id: null, // Laisse à null, SQLite l'auto-incrémente
      type: _typeSelectionne,
      sujet: sujet,
      message: message,
      dateSoumission: DateTime.now(),
      statut: 'en_attente',
      nomEmploye: widget.employe.nom,
      cinEmploye: widget.employe.cin ?? '', // ✅ Gère le cas où cin est null
      dateDebut: _typeSelectionne == 'Congé' ? _dateDebut : null,
      dateFin: _typeSelectionne == 'Congé' ? _dateFin : null,
      fichierPath: _fichierSelectionne?.path,
    );

    try {
      // ✅ Vérifie que la méthode insertDemande existe dans DatabaseHelper
      await _dbHelper.insertDemande(demande);

      // ✅ Envoie une notification à l'admin
      await notificationService.showDemandeNotification(widget.employe.nom, _typeSelectionne);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Demande envoyée avec succès")),
      );

      Navigator.pop(context);
    } on FormatException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur de format : $e")),
      );
    } on Exception catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur inattendue : $e")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nouvelle Demande")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                value: _typeSelectionne,
                items: _types.map((type) {
                  return DropdownMenuItem(value: type, child: Text(type));
                }).toList(),
                onChanged: (value) => setState(() => _typeSelectionne = value!),
                decoration: const InputDecoration(labelText: "Type de demande"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _sujetController,
                decoration: const InputDecoration(labelText: "Sujet"),
                enabled: !_isLoading,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _messageController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: "Message"),
                enabled: !_isLoading,
              ),
              if (_typeSelectionne == 'Congé') ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _dateDebutController,
                        decoration: const InputDecoration(labelText: "Date de début"),
                        readOnly: true,
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.calendar_today), onPressed: () => _selectDate(true)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _dateFinController,
                        decoration: const InputDecoration(labelText: "Date de fin"),
                        readOnly: true,
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.calendar_today), onPressed: () => _selectDate(false)),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.attach_file),
                label: const Text("Joindre un fichier"),
                onPressed: _isLoading ? null : _choisirFichier,
              ),
              if (_fichierSelectionne != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text("Fichier joint : ${path.basename(_fichierSelectionne!.path)}"),
                ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white))
                    : const Icon(Icons.send),
                label: const Text("Envoyer Demande"),
                onPressed: _isLoading ? null : _envoyerDemande,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  disabledBackgroundColor: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _sujetController.dispose();
    _messageController.dispose();
    _dateDebutController.dispose();
    _dateFinController.dispose();
    super.dispose();
  }
}