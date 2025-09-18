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
  final Employe employe;

  const ProfilEmployePage({Key? key, required this.codePin, required this.employe}) : super(key: key);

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
        title: const Text("Mon Profil"),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _sauvegarder,
            tooltip: "Sauvegarder",
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Informations fixes
              CircleAvatar(
                radius: 70,
                backgroundColor: Colors.grey[300],
                backgroundImage: _photo != null ? FileImage(_photo!) : null,
                child: _photo == null ? const Icon(Icons.person, size: 80, color: Colors.grey) : null,
              ),
              const SizedBox(height: 8),
              Text(
                widget.employe.nom,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                "CIN: ${widget.employe.cin ?? 'Non renseigné'}",
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 32),

              // Formulaire
              _buildTextField("Prénom", _prenomController),
              _buildTextField("Téléphone", _telephoneController),
              _buildTextField("Type de contrat", _typeContratController),
              _buildTextField("Poste", _posteController),
              _buildTextField("Adresse", _adresseController, maxLines: 3),
              _buildDateField(),
              _buildPhotoButton(),
              const SizedBox(height: 48),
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

  Widget _buildPhotoButton() {
    return ElevatedButton.icon(
      onPressed: _choisirPhoto,
      icon: const Icon(Icons.photo),
      label: const Text("Modifier la photo"),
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