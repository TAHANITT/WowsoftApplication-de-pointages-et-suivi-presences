
/*
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import '../models/profil.dart';
import '../services/database_helper.dart';

class ProfilEmployePage extends StatefulWidget {
  final String codePin; // On passe le codePin, pas l'objet Employe complet
  final String nom; // Pour affichage

  const ProfilEmployePage({Key? key, required this.codePin, required this.nom}) : super(key: key);

  @override
  _ProfilEmployePageState createState() => _ProfilEmployePageState();
}

class _ProfilEmployePageState extends State<ProfilEmployePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _typeContratController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();
  final TextEditingController _posteController = TextEditingController();

  DateTime? _dateNaissance;
  File? _photo;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfil();
  }

  Future<void> _loadProfil() async {
    final profil = await _dbHelper.getProfilByCodePin(widget.codePin);
    if (profil != null) {
      setState(() {
        _prenomController.text = profil.prenom ?? '';
        _telephoneController.text = profil.telephone ?? '';
        _typeContratController.text = profil.typeContrat ?? '';
        _adresseController.text = profil.adresse ?? '';
        _posteController.text = profil.poste ?? '';
        _dateNaissance = profil.dateNaissance != null ? DateTime.parse(profil.dateNaissance!) : null;
        _photo = profil.photoPath != null ? File(profil.photoPath!) : null;
      });
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateNaissance ?? DateTime(1990),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dateNaissance = picked;
      });
    }
  }

  Future<void> _choisirPhoto() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _photo = File(pickedFile.path);
      });
    }
  }

  Future<void> _sauvegarder() async {
    final profil = Profil(
      codePin: widget.codePin,
      prenom: _prenomController.text.trim(),
      telephone: _telephoneController.text.trim(),
      typeContrat: _typeContratController.text.trim(),
      adresse: _adresseController.text.trim(),
      dateNaissance: _dateNaissance?.toIso8601String(),
      poste: _posteController.text.trim(),
      photoPath: _photo?.path,
    );

    await _dbHelper.insertProfil(profil);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profil mis à jour avec succès")),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Profil : ${widget.nom}")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: _photo != null ? FileImage(_photo!) : null,
                child: _photo == null ? const Icon(Icons.person, size: 50) : null,
              ),
              TextButton.icon(
                icon: const Icon(Icons.photo),
                label: const Text("Choisir une photo"),
                onPressed: _choisirPhoto,
              ),
              const SizedBox(height: 12),
              TextField(controller: _prenomController, decoration: const InputDecoration(labelText: "Prénom")),
              const SizedBox(height: 12),
              TextField(controller: _telephoneController, decoration: const InputDecoration(labelText: "Téléphone")),
              const SizedBox(height: 12),
              TextField(controller: _typeContratController, decoration: const InputDecoration(labelText: "Type de contrat")),
              const SizedBox(height: 12),
              TextField(controller: _adresseController, decoration: const InputDecoration(labelText: "Adresse")),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        labelText: "Date de naissance",
                        hintText: _dateNaissance?.toIso8601String().split('T').first ?? 'Sélectionner',
                      ),
                      readOnly: true,
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.calendar_today), onPressed: _selectDate),
                ],
              ),
              const SizedBox(height: 12),
              TextField(controller: _posteController, decoration: const InputDecoration(labelText: "Poste")),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text("Sauvegarder"),
                onPressed: _sauvegarder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

*/
// lib/screens/profil_empolye_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import '../models/employe.dart';
import '../models/profil.dart';
import '../services/database_helper.dart';

class ProfilEmployePage extends StatefulWidget {
  final String codePin;
  final String nom;
  final String? cin;

  const ProfilEmployePage({Key? key, required this.codePin, required this.nom, this.cin}) : super(key: key);

  @override
  _ProfilEmployePageState createState() => _ProfilEmployePageState();
}

class _ProfilEmployePageState extends State<ProfilEmployePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _typeContratController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();
  final TextEditingController _posteController = TextEditingController();

  DateTime? _dateNaissance;
  File? _photo;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfil();
  }

  Future<void> _loadProfil() async {
    final profil = await _dbHelper.getProfilByCodePin(widget.codePin);
    if (profil != null) {
      setState(() {
        _prenomController.text = profil.prenom ?? '';
        _telephoneController.text = profil.telephone ?? '';
        _typeContratController.text = profil.typeContrat ?? '';
        _adresseController.text = profil.adresse ?? '';
        _posteController.text = profil.poste ?? '';
        _dateNaissance = profil.dateNaissance != null ? DateTime.parse(profil.dateNaissance!) : null;
        _photo = profil.photoPath != null ? File(profil.photoPath!) : null;
      });
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateNaissance ?? DateTime(1990),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _dateNaissance) {
      setState(() {
        _dateNaissance = picked;
      });
    }
  }

  Future<void> _choisirPhoto() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _photo = File(pickedFile.path);
      });
    }
  }

  Future<void> _sauvegarder() async {
    if (_prenomController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Le prénom est obligatoire")),
      );
      return;
    }

    final profil = Profil(
      codePin: widget.codePin,
      prenom: _prenomController.text.trim(),
      telephone: _telephoneController.text.trim(),
      typeContrat: _typeContratController.text.trim(),
      adresse: _adresseController.text.trim(),
      dateNaissance: _dateNaissance?.toIso8601String(),
      poste: _posteController.text.trim(),
      photoPath: _photo?.path,
    );

    try {
      await _dbHelper.insertProfil(profil);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profil mis à jour avec succès")),
      );
      Navigator.pop(context);
    } on Exception catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors de la sauvegarde : $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Profil : ${widget.nom}"),
        actions: [
          TextButton(
            onPressed: _sauvegarder,
            child: const Text(
              "Enregistrer",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Informations fixes
              Row(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: _photo != null ? FileImage(_photo!) : null,
                    child: _photo == null ? const Icon(Icons.person, size: 50) : null,
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.nom,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "CIN: ${widget.cin ?? 'Non renseigné'}",
                        style: const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Formulaire
              _buildTextField("Prénom", _prenomController),
              const SizedBox(height: 12),
              _buildTextField("Téléphone", _telephoneController),
              const SizedBox(height: 12),
              _buildTextField("Type de contrat", _typeContratController),
              const SizedBox(height: 12),
              _buildTextField("Poste", _posteController),
              const SizedBox(height: 12),
              _buildTextField("Adresse", _adresseController, maxLines: 3),
              const SizedBox(height: 12),
              _buildDateField(),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _choisirPhoto,
                icon: const Icon(Icons.photo),
                label: const Text("Choisir une photo"),
              ),
              if (_photo != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text("Photo sélectionnée : ${path.basename(_photo!.path)}"),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      maxLines: maxLines,
    );
  }

  Widget _buildDateField() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: TextEditingController(
              text: _dateNaissance?.toIso8601String().split('T').first ?? '',
            ),
            decoration: const InputDecoration(
              labelText: "Date de naissance",
              border: OutlineInputBorder(),
            ),
            readOnly: true,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.calendar_today),
          onPressed: _selectDate,
        ),
      ],
    );
  }

  @override
  void dispose() {
    _prenomController.dispose();
    _telephoneController.dispose();
    _typeContratController.dispose();
    _adresseController.dispose();
    _posteController.dispose();
    super.dispose();
  }
}