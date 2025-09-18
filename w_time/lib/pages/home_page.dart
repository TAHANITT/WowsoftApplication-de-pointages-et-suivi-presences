/*
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/employe.dart';
import '../models/pointage.dart';
import '../models/demande.dart';
import '../services/database_helper.dart';
import 'analyse_retard_page.dart';
import 'mes_demandes_pages.dart';
import 'gestion_profils_page.dart';
import 'profil_empolye_page.dart';
import 'gestion_demande_page.dart';

class HomeScreen extends StatefulWidget {
  final Employe employe;

  const HomeScreen({super.key, required this.employe});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // 🔍 Pour les employés
  DateTime _selectedDate = DateTime.now();

  late Future<List<Pointage>> _pointages;

  // 🔘 Contrôle l'affichage des pointages (admin)
  bool _showPointages = false;

  bool get isAdmin => widget.employe.role.toLowerCase() == 'admin';

  @override
  void initState() {
    super.initState();
    _pointages = _loadPointages();
  }

  Future<List<Pointage>> _loadPointages() async {
    if (isAdmin) {
      return [];
    } else {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      return await _dbHelper.getPointagesByCodePinAndDate(widget.employe.codePin, dateStr);
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _pointages = _loadPointages();
      });
    }
  }

  void _envoyerDemande() {
    Navigator.pushNamed(context, '/demande', arguments: widget.employe);
  }

  void _voirMesDemandes() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MesDemandesPage(nomEmploye: widget.employe.nom),
      ),
    );
  }

  void _voirAnalyse() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AnalyseRetardPage(employe: widget.employe),
      ),
    );
  }

  void _voirGestionProfils() {
    Navigator.pushNamed(context, '/gestion_employes');
  }

  void _voirMonProfil() {
    Navigator.pushNamed(
      context,
      '/profil_employe',
      arguments: {
        'codePin': widget.employe.codePin,
        'nom': widget.employe.nom,
        'cin': widget.employe.cin,
      },
    );
  }

  void _voirEntreprise() {
    Navigator.pushNamed(context, '/entreprise', arguments: isAdmin);
  }

  void _togglePointages() {
    setState(() {
      _showPointages = !_showPointages;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Bonjour ${widget.employe.nom}',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.amber, // ✅ Fond jaune
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.business, color: Colors.black), // noir pour contraste
            tooltip: 'Informations Entreprise',
            onPressed: _voirEntreprise,
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 👤 En-tête utilisateur
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.black,
                    child: Text(
                      widget.employe.nom[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.employe.nom,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isAdmin ? 'Administrateur' : 'Employé',
                          style: const TextStyle(color: Colors.black54, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 🔔 Badge pour les demandes (admin uniquement)
            if (isAdmin)
              FutureBuilder<List<Demande>>(
                future: _dbHelper.getDemandesEnAttente(),
                builder: (ctx, snapshot) {
                  final count = snapshot.data?.length ?? 0;
                  if (count > 0) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.amber[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.warning, color: Colors.black, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '$count demande(s) en attente',
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),

            // 🔘 Menu des actions
            _buildActionTile(Icons.dashboard, "Accueil", () {}),
            const Divider(),
            if (isAdmin) ...[
              _buildActionTile(Icons.access_time, "Analyse des Présences", _voirAnalyse),
              _buildActionTile(Icons.message, "Gérer les Demandes", () => Navigator.pushNamed(context, '/gestion_demandes')),
              _buildActionTile(Icons.people, "Gérer les Employés", _voirGestionProfils),
              _buildActionTile(Icons.add_circle, "Ajouter Pointage", () => Navigator.pushNamed(context, '/admin_pointage')),
            ] else ...[
              _buildActionTile(Icons.note_add, "Envoyer une Demande", _envoyerDemande),
              _buildActionTile(Icons.history, "Mes Demandes", _voirMesDemandes),
              _buildActionTile(Icons.person, "Mon Profil", _voirMonProfil),
            ],
            const Divider(),

            // 🔍 Filtre par date (uniquement pour l'employé)
            if (!isAdmin)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    const Text("Date : "),
                    Text(
                      DateFormat('dd/MM/yyyy').format(_selectedDate),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 16, color: Colors.black),
                      label: const Text("Changer"),
                      onPressed: _selectDate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber[100],
                        foregroundColor: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),

            // 🔘 Bouton "Afficher les pointages" (admin)
            if (isAdmin)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ElevatedButton.icon(
                  icon: Icon(
                    _showPointages ? Icons.visibility_off : Icons.visibility,
                    color: Colors.black,
                  ),
                  label: Text(
                    _showPointages ? "Masquer les Pointages" : "Afficher les Pointages",
                    style: const TextStyle(color: Colors.black),
                  ),
                  onPressed: _togglePointages,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                  ),
                ),
              ),

            // 🔘 Affichage des pointages (admin)
            if (isAdmin && _showPointages)
              _buildAdminPointagesSection(),

            // 🔘 Affichage des pointages (employé)
            if (!isAdmin)
              FutureBuilder<List<Pointage>>(
                future: _pointages,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("Aucun pointage pour cette date."));
                  }
                  return _buildPointagesList(snapshot.data!);
                },
              ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(IconData icon, String label, VoidCallback onPressed) {
    return ListTile(
      leading: Icon(icon, color: Colors.amber), // ✅ Icônes en jaune
      title: Text(
        label,
        style: const TextStyle(fontSize: 16, color: Colors.black),
      ),
      onTap: onPressed,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: Colors.white,
      hoverColor: Colors.amber[50],
    );
  }

  Widget _buildAdminPointagesSection() {
    return FutureBuilder<List<Pointage>>(
      future: _dbHelper.getAllPointages(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Aucun pointage à afficher.")); // ✅
        }
        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.list, color: Colors.black),
                    const SizedBox(width: 8),
                    Text(
                      "Tous les Pointages (${snapshot.data!.length})",
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: snapshot.data!.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final p = snapshot.data![index];
                  final date = DateTime.parse(p.horodatage);
                  final formattedTime = "${date.hour}:${date.minute.toString().padLeft(2, '0')}";
                  return ListTile(
                    leading: Icon(
                      p.type.toLowerCase() == 'entrée' ? Icons.login : Icons.logout,
                      color: p.type.toLowerCase() == 'entrée' ? Colors.green : Colors.red,
                    ),
                    title: Text(
                      p.type,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(formattedTime),
                    trailing: Text(
                      p.nom,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPointagesList(List<Pointage> pointages) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: pointages.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final p = pointages[index];
          final date = DateTime.parse(p.horodatage);
          final formattedTime = "${date.hour}:${date.minute.toString().padLeft(2, '0')}";
          return ListTile(
            leading: Icon(
                p.type.toLowerCase() == 'entrée' ? Icons.login : Icons.logout,
                color: p.type.toLowerCase() == 'entrée' ? Colors.green : Colors.red,
               // ✅ Icône jaune
            ),
            title: Text(
              p.type,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(formattedTime),
            trailing: Text(
              DateFormat('dd/MM').format(date),
              style: const TextStyle(color: Colors.black54),
            ),
          );
        },
      ),
    );
  }
}

*/




import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/employe.dart';
import '../models/demande.dart';
import '../models/pointage.dart';
import '../services/database_helper.dart';
import '../services/notification_service.dart';
import 'analyse_retard_page.dart';
import 'demande_service_page.dart';
import 'gestion_demande_page.dart';
import 'gestion_profils_page.dart';
import 'admin_pointage_page.dart';
import 'mes_demandes_pages.dart';
import 'profil_empolye_page.dart';

class HomeScreen extends StatefulWidget {
  final Employe employe;

  const HomeScreen({Key? key, required this.employe}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // 🔍 Pour les employés
  DateTime _selectedDate = DateTime.now();
  late Future<List<Pointage>> _pointages;

  // 🔘 Contrôle l'affichage des pointages (admin)
  bool _showPointages = false;
  bool get isAdmin => widget.employe.role.toLowerCase() == 'admin';

  @override
  void initState() {
    super.initState();
    _pointages = _loadPointages();
  }

  Future<List<Pointage>> _loadPointages() async {
    if (isAdmin) {
      return [];
    } else {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      return await _dbHelper.getPointagesByNomAndDate(widget.employe.nom, dateStr);
    }
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _pointages = _loadPointages();
      });
    }
  }

  void _togglePointages() {
    setState(() {
      _showPointages = !_showPointages;
    });
  }

  void _voirAnalyse() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AnalyseRetardPage(employe: widget.employe)),
    );
  }

  void _envoyerDemande() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DemandeServicePage(employe: widget.employe),
      ),
    );
  }

  void _voirMesDemandes() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MesDemandesPage(nomEmploye: widget.employe.nom),
      ),
    );
  }

  void _voirMonProfil() {
    Navigator.pushNamed(
      context,
      '/profil_employe',
      arguments: {'codePin': widget.employe.codePin, 'nom': widget.employe.nom, 'cin': widget.employe.cin},
    );
  }

  void _voirGestionProfils() {
    Navigator.pushNamed(context, '/gestion_employes');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ✅ AppBar mis à jour
      appBar: AppBar(
        title: Text(
          'Bonjour ${widget.employe.nom}',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.amber,
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.business, color: Colors.black),
            tooltip: 'Informations Entreprise',
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/entreprise',
                arguments: isAdmin,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 👤 En-tête utilisateur
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.black,
                    child: Text(
                      widget.employe.nom[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.employe.nom,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isAdmin ? 'Administrateur' : 'Employé',
                          style: const TextStyle(color: Colors.black54, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 🔔 Badge pour les demandes (admin uniquement)
            if (isAdmin)
              FutureBuilder<List<Demande>>(
                future: _dbHelper.getDemandesEnAttente(),
                builder: (ctx, snapshot) {
                  final count = snapshot.data?.length ?? 0;
                  if (count > 0) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.amber[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.warning, color: Colors.black, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '$count demande(s) en attente',
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),

            // 🔘 Menu des actions
            _buildActionTile(Icons.dashboard, "Accueil", () {}),
            const Divider(),
            if (isAdmin)
              ...[
                _buildActionTile(Icons.access_time, "Analyse des Présences", _voirAnalyse),
                _buildActionTile(Icons.person_rounded, "Listes des Employés", () => Navigator.pushNamed(context, '/gestion_profil')),
                _buildActionTile(Icons.message, "Gérer les Demandes", () => Navigator.pushNamed(context, '/gestion_demandes')),
                // ✅ Bouton pour accéder à la gestion des employés
                _buildActionTile(Icons.people, "Gérer les Employés", _voirGestionProfils),
                _buildActionTile(Icons.add_circle, "Ajouter Pointage", () => Navigator.pushNamed(context, '/admin_pointage')),
              ]
            else
              ...[
                _buildActionTile(Icons.note_add, "Envoyer une Demande", _envoyerDemande),
                _buildActionTile(Icons.history, "Mes Demandes", _voirMesDemandes),
                _buildActionTile(Icons.person, "Mon Profil", _voirMonProfil),
              ],
            const Divider(),

            // 🔍 Filtre par date (uniquement pour l'employé)
            if (!isAdmin)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    const Text("Date : "),
                    Text(
                      DateFormat('dd/MM/yyyy').format(_selectedDate),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 16, color: Colors.black),
                      label: const Text("Changer"),
                      onPressed: _selectDate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber[100],
                        foregroundColor: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),

            // 🔘 Bouton "Afficher les pointages" (admin)
            if (isAdmin)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ElevatedButton.icon(
                  icon: Icon(
                    _showPointages ? Icons.visibility_off : Icons.visibility,
                    color: Colors.black,
                  ),
                  label: Text(
                    _showPointages ? "Masquer les Pointages" : "Afficher les Pointages",
                    style: const TextStyle(color: Colors.black),
                  ),
                  onPressed: _togglePointages,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                  ),
                ),
              ),

            // 🔘 Affichage des pointages (admin)
            if (isAdmin && _showPointages)
              _buildAdminPointagesSection(),

            // 🔘 Affichage des pointages (employé)
            if (!isAdmin)
              FutureBuilder<List<Pointage>>(
                future: _pointages,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("Aucun pointage pour cette date."));
                  }
                  return _buildPointagesList(snapshot.data!);
                },
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(IconData icon, String label, VoidCallback onPressed) {
    return ListTile(
      leading: Icon(icon, color: Colors.amber),
      title: Text(
        label,
        style: const TextStyle(fontSize: 16, color: Colors.black),
      ),
      onTap: onPressed,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: Colors.white,
      hoverColor: Colors.amber[50],
    );
  }

  Widget _buildAdminPointagesSection() {
    return FutureBuilder<List<Pointage>>(
      future: _dbHelper.getAllPointages(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Aucun pointage à afficher."));
        }
        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.list, color: Colors.black),
                    const SizedBox(width: 8),
                    Text(
                      "Tous les Pointages (${snapshot.data!.length})",
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: snapshot.data!.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final p = snapshot.data![index];
                  final date = DateTime.parse(p.horodatage);
                  final formattedDate = DateFormat('dd/MM/yyyy').format(date);
                  final formattedTime = DateFormat('HH:mm:ss').format(date);

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: p.type == 'entrée' ? Colors.green : Colors.red,
                      child: Text(
                        p.type[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      p.nom,
                      style: const TextStyle(color: Colors.black),
                    ),
                    subtitle: Text('$formattedDate à $formattedTime'),
                    trailing: Text(
                      p.type,
                      style: TextStyle(
                        color: p.type == 'entrée' ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPointagesList(List<Pointage> pointages) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: pointages.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final p = pointages[index];
          final date = DateTime.parse(p.horodatage);
          final formattedTime = DateFormat('HH:mm:ss').format(date);

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: p.type == 'entrée' ? Colors.green : Colors.red,
              child: Text(
                p.type[0].toUpperCase(),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(
              p.nom,
              style: const TextStyle(color: Colors.black),
            ),
            subtitle: Text(formattedTime),
            trailing: Text(
              p.type,
              style: TextStyle(
                color: p.type == 'entrée' ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        },
      ),
    );
  }
}