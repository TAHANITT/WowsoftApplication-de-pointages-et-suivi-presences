/*import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/entreprise.dart';
import '../services/database_helper.dart';

class EntrepriseInfoPage extends StatefulWidget {
  final bool isAdmin;

  const EntrepriseInfoPage({super.key, required this.isAdmin});

  @override
  _EntrepriseInfoPageState createState() => _EntrepriseInfoPageState();
}

class _EntrepriseInfoPageState extends State<EntrepriseInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final dbHelper = DatabaseHelper();
  Entreprise? entreprise;

  final _nomController = TextEditingController();
  final _fondateurController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _joursTravailController = TextEditingController();
  final _heuresTravailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadEntreprise();
  }

  Future<void> _loadEntreprise() async {
    final ent = await dbHelper.getEntreprise();
    if (ent != null) {
      setState(() {
        entreprise = ent;
        _nomController.text = ent.nom;
        _fondateurController.text = ent.fondateur;
        _emailController.text = ent.email;
        _telephoneController.text = ent.telephone;
        _joursTravailController.text = ent.joursTravail;
        _heuresTravailController.text = ent.heuresTravail;
      });
    }
  }

  Future<void> _saveEntreprise() async {
    if (_formKey.currentState!.validate()) {
      final newEnt = Entreprise(
        id: entreprise?.id ?? 1,
        nom: _nomController.text,
        fondateur: _fondateurController.text,
        email: _emailController.text,
        telephone: _telephoneController.text,
        logoPath: 'assets/logo.png',
        joursTravail: _joursTravailController.text,
        heuresTravail: _heuresTravailController.text,
      );

      if (entreprise == null) {
        await dbHelper.insertEntreprise(newEnt);
      } else {
        await dbHelper.updateEntreprise(newEnt);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informations enregistrées')),
      );
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _fondateurController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    _joursTravailController.dispose();
    _heuresTravailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[50],
      appBar: AppBar(
        title: const Text('Entreprise'),
        centerTitle: true,
        backgroundColor: Colors.grey,
        elevation: 0,
      ),
      body: entreprise == null && !widget.isAdmin
          ? const Center(child: Text("Aucune donnée disponible."))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Card(
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  CircleAvatar(
                    backgroundImage: const AssetImage('assets/logo.png'),
                    radius: 50,
                    backgroundColor: Colors.grey[200],
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _nomController,
                    label: "Nom de l'entreprise",
                    icon: Icons.business,
                    enabled: widget.isAdmin,
                  ),
                  _buildTextField(
                    controller: _fondateurController,
                    label: "Fondateur",
                    icon: Icons.person,
                    enabled: widget.isAdmin,
                  ),
                  _buildTextField(
                    controller: _emailController,
                    label: "Email",
                    icon: Icons.email,
                    enabled: widget.isAdmin,
                  ),
                  _buildTextField(
                    controller: _telephoneController,
                    label: "Téléphone",
                    icon: Icons.phone,
                    enabled: widget.isAdmin,
                  ),
                  _buildTextField(
                    controller: _joursTravailController,
                    label: "Jours de travail",
                    icon: FontAwesomeIcons.calendarDays,
                    enabled: widget.isAdmin,
                  ),
                  _buildTextField(
                    controller: _heuresTravailController,
                    label: "Heures de travail",
                    icon: FontAwesomeIcons.clock,
                    enabled: widget.isAdmin,
                  ),
                  const SizedBox(height: 25),
                  if (widget.isAdmin)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text("Enregistrer"),
                      onPressed: _saveEntreprise,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.grey,
                        textStyle: const TextStyle(fontSize: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool enabled,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.grey),
          filled: true,
          fillColor: enabled ? Colors.white : Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (val) => (label.contains("Nom") && val!.isEmpty) ? 'Champ requis' : null,
      ),
    );
  }
}
*/


import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/entreprise.dart';
import '../services/database_helper.dart';

class EntrepriseInfoPage extends StatefulWidget {
  final bool isAdmin;

  const EntrepriseInfoPage({super.key, required this.isAdmin});

  @override
  _EntrepriseInfoPageState createState() => _EntrepriseInfoPageState();
}

class _EntrepriseInfoPageState extends State<EntrepriseInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  Entreprise? entreprise;

  final _nomController = TextEditingController();
  final _fondateurController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _joursTravailController = TextEditingController();
  final _heuresTravailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadEntreprise();
  }

  Future<void> _loadEntreprise() async {
    final ent = await _dbHelper.getEntreprise();
    if (ent != null) {
      setState(() {
        entreprise = ent;
        _nomController.text = ent.nom;
        _fondateurController.text = ent.fondateur;
        _emailController.text = ent.email;
        _telephoneController.text = ent.telephone;
        _joursTravailController.text = ent.joursTravail;
        _heuresTravailController.text = ent.heuresTravail;
      });
    }
  }

  // lib/screens/entrepriseinfo_page.dart

  Future<void> _saveEntreprise() async {
    if (_formKey.currentState!.validate()) {
      final newEnt = Entreprise(
        id: entreprise?.id ?? 1,
        nom: _nomController.text,
        fondateur: _fondateurController.text,
        email: _emailController.text,
        telephone: _telephoneController.text,
        logoPath: 'assets/logo.png',
        joursTravail: _joursTravailController.text,
        heuresTravail: _heuresTravailController.text,
      );

      if (entreprise == null) {
        await _dbHelper.insertEntreprise(newEnt);
      } else {
        await _dbHelper.updateEntreprise(newEnt);
      }

      // ✅ LOG DE DÉBOGAGE
      print("✅ Entreprise enregistrée :");
      print("  - joursTravail: '${newEnt.joursTravail}'");
      print("  - heuresTravail: '${newEnt.heuresTravail}'");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informations enregistrées')),
      );
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _fondateurController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    _joursTravailController.dispose();
    _heuresTravailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[50],
      appBar: AppBar(
        title: const Text('Entreprise'),
        centerTitle: true,
        backgroundColor: Colors.amber,
        elevation: 0,
      ),
      body: entreprise == null && !widget.isAdmin
          ? const Center(child: Text("Aucune donnée disponible."))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Card(
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  CircleAvatar(
                    backgroundImage: const AssetImage('assets/logo.png'),
                    radius: 50,
                    backgroundColor: Colors.grey[200],
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _nomController,
                    label: "Nom de l'entreprise",
                    icon: Icons.business,
                    enabled: widget.isAdmin,
                  ),
                  _buildTextField(
                    controller: _fondateurController,
                    label: "Fondateur",
                    icon: Icons.person,
                    enabled: widget.isAdmin,
                  ),
                  _buildTextField(
                    controller: _emailController,
                    label: "Email",
                    icon: Icons.email,
                    enabled: widget.isAdmin,
                  ),
                  _buildTextField(
                    controller: _telephoneController,
                    label: "Téléphone",
                    icon: Icons.phone,
                    enabled: widget.isAdmin,
                  ),
                  _buildTextField(
                    controller: _joursTravailController,
                    label: "Jours de travail",
                    icon: FontAwesomeIcons.calendarDays,
                    enabled: widget.isAdmin,
                  ),
                  _buildTextField(
                    controller: _heuresTravailController,
                    label: "Heures de travail",
                    icon: FontAwesomeIcons.clock,
                    enabled: widget.isAdmin,
                    hintText: "ex: 08:00 à 12:00 et 14:00 à 18:00",
                  ),
                  const SizedBox(height: 25),
                  if (widget.isAdmin)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text("Enregistrer"),
                      onPressed: _saveEntreprise,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.grey,
                        textStyle: const TextStyle(fontSize: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool enabled,
    String? hintText,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          prefixIcon: Icon(icon, color: Colors.grey),
          filled: true,
          fillColor: enabled ? Colors.white : Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (val) => val!.isEmpty ? 'Champ requis' : null,
      ),
    );
  }
}