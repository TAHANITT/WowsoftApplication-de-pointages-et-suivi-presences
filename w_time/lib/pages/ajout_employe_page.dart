/*
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/employe.dart';
import '../models/profil.dart';
import '../services/database_helper.dart';

class AjoutEmployePage extends StatefulWidget {
  const AjoutEmployePage({Key? key}) : super(key: key);

  @override
  _AjoutEmployePageState createState() => _AjoutEmployePageState();
}

class _AjoutEmployePageState extends State<AjoutEmployePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _cinController = TextEditingController();
  final TextEditingController _codePinController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _typeContratController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();
  final TextEditingController _posteController = TextEditingController();

  DateTime? _dateNaissance;
  String _role = 'employe';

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

  Future<void> _ajouterEmploye() async {
    final nom = _nomController.text.trim();
    final cin = _cinController.text.trim();
    final codePin = _codePinController.text.trim();

    if (nom.isEmpty || codePin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nom et Code PIN sont obligatoires")),
      );
      return;
    }

    if (!codePin.isNumericOnly || codePin.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Le Code PIN doit contenir exactement 4 chiffres")),
      );
      return;
    }

    try {
      final employe = Employe(
        nom: nom,
        cin: cin,
        role: _role,
        codePin: codePin,
      );
      await _dbHelper.insertEmploye(employe);

      final profil = Profil(
        codePin: codePin,
        prenom: _prenomController.text.trim(),
        telephone: _telephoneController.text.trim(),
        typeContrat: _typeContratController.text.trim(),
        adresse: _adresseController.text.trim(),
        dateNaissance: _dateNaissance?.toIso8601String(),
        poste: _posteController.text.trim(),
      );
      await _dbHelper.insertProfil(profil);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Employé ajouté avec succès")),
      );
      Navigator.pop(context);
    } on Exception catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors de l'ajout : $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un Employé"),
        actions: [
          TextButton(
            onPressed: _ajouterEmploye,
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
              _buildTextField("Nom *", _nomController),
              const SizedBox(height: 12),
              _buildTextField("CIN", _cinController),
              const SizedBox(height: 12),
              TextField(
                controller: _codePinController,
                decoration: const InputDecoration(
                  labelText: "Code PIN *",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _role,
                items: ['employe', 'admin'].map((role) {
                  return DropdownMenuItem(
                    value: role,
                    child: Text(role.capitalize), // ✅ Utilise l'extension
                  );
                }).toList(),
                onChanged: (value) => setState(() => _role = value!),
                decoration: const InputDecoration(
                  labelText: "Rôle",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Informations Personnelles",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 32),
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
    _nomController.dispose();
    _cinController.dispose();
    _codePinController.dispose();
    _prenomController.dispose();
    _telephoneController.dispose();
    _typeContratController.dispose();
    _adresseController.dispose();
    _posteController.dispose();
    super.dispose();
  }
}

// ✅ Extension pour capitaliser le premier caractère
extension on String {
  String get capitalize => length > 0 ? '${this[0].toUpperCase()}${substring(1)}' : this;
}

// ✅ Extension pour vérifier si une chaîne contient uniquement des chiffres
extension on String {
  bool get isNumericOnly => RegExp(r'^[0-9]+$').hasMatch(this);
}

 */
// lib/screens/ajout_employe_page.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/employe.dart';
import '../models/profil.dart';
import '../services/database_helper.dart';
import '../services/api_service.dart'; // ✅ Importez ApiService

class AjoutEmployePage extends StatefulWidget {
  const AjoutEmployePage({Key? key}) : super(key: key);

  @override
  _AjoutEmployePageState createState() => _AjoutEmployePageState();
}

class _AjoutEmployePageState extends State<AjoutEmployePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final ApiService _apiService = ApiService(); // ✅ Instanciez ApiService
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _cinController = TextEditingController();
  final TextEditingController _codePinController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _typeContratController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();
  final TextEditingController _posteController = TextEditingController();

  DateTime? _dateNaissance;
  String _role = 'employe';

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

  Future<void> _ajouterEmploye() async {
    final nom = _nomController.text.trim();
    final cin = _cinController.text.trim();
    final codePin = _codePinController.text.trim();

    if (nom.isEmpty || codePin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nom et Code PIN sont obligatoires")),
      );
      return;
    }

    if (!codePin.isNumericOnly || codePin.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Le Code PIN doit contenir exactement 4 chiffres")),
      );
      return;
    }

    try {
      // ✅ Créer l'objet Employe
      final employe = Employe(
        nom: nom,
        cin: cin,
        role: _role,
        codePin: codePin,
      );

      // ✅ Envoyer à l'API Flask
      final response = await _apiService.createEmploye(employe);
      if (response) {
        // ✅ Optionnel : Stocker localement aussi
        // await _dbHelper.insertEmploye(employe);

        // ✅ Créer et envoyer le profil
        final profil = Profil(
          codePin: codePin,
          prenom: _prenomController.text.trim(),
          telephone: _telephoneController.text.trim(),
          typeContrat: _typeContratController.text.trim(),
          adresse: _adresseController.text.trim(),
          dateNaissance: _dateNaissance?.toIso8601String(),
          poste: _posteController.text.trim(),
        );
        // Vous pouvez aussi créer un ApiService pour les profils
        // await _apiService.createProfil(profil);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Employé ajouté avec succès")),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Échec de l'ajout sur le serveur")),
        );
      }
    } on Exception catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur réseau : $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un Employé"),
        actions: [
          TextButton(
            onPressed: _ajouterEmploye,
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
              _buildTextField("Nom *", _nomController),
              const SizedBox(height: 12),
              _buildTextField("CIN", _cinController),
              const SizedBox(height: 12),
              TextField(
                controller: _codePinController,
                decoration: const InputDecoration(
                  labelText: "Code PIN *",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _role,
                items: ['employe', 'admin'].map((role) {
                  return DropdownMenuItem(
                    value: role,
                    child: Text(role.capitalize),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _role = value!),
                decoration: const InputDecoration(
                  labelText: "Rôle",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Informations Personnelles",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 32),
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
    _nomController.dispose();
    _cinController.dispose();
    _codePinController.dispose();
    _prenomController.dispose();
    _telephoneController.dispose();
    _typeContratController.dispose();
    _adresseController.dispose();
    _posteController.dispose();
    super.dispose();
  }
}

extension on String {
  String get capitalize => length > 0 ? '${this[0].toUpperCase()}${substring(1)}' : this;
}

extension on String {
  bool get isNumericOnly => RegExp(r'^[0-9]+$').hasMatch(this);
}