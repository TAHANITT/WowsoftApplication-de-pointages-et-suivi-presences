
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/employe.dart';
import '../models/pointage.dart';
import '../models/entreprise.dart';
import '../services/database_helper.dart';

class AnalyseRetardPage extends StatefulWidget {
  final Employe employe;

  const AnalyseRetardPage({Key? key, required this.employe}) : super(key: key);

  @override
  _AnalyseRetardPageState createState() => _AnalyseRetardPageState();
}

class _AnalyseRetardPageState extends State<AnalyseRetardPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Pointage> pointages = [];
  DateTime selectedDate = DateTime.now();
  String nomRecherche = "";
  String cinRecherche = "";

  // Données de l'entreprise
  TimeOfDay? heureEntreePrev;
  TimeOfDay? heureSortieMidi;
  TimeOfDay? heureEntreeApresMidi;
  TimeOfDay? heureSortiePrev;
  Duration dureeTravailPrev = Duration.zero;

  // Résultats du calcul
  TimeOfDay? heureEntree;
  TimeOfDay? heureSortie;
  Duration dureeTravail = Duration.zero;
  Duration retard = Duration.zero;

  @override
  void initState() {
    super.initState();
    _loadEntreprise();
  }

  Future<void> _loadEntreprise() async {
    try {
      final entreprise = await _dbHelper.getEntreprise();
      if (entreprise != null) {
        final horaires = entreprise.heuresTravail;
        // Ex: "08:00 à 12:00 et 14:00 à 18:00"
        final RegExp reg = RegExp(r'(\d{2}:\d{2}) à (\d{2}:\d{2}) et (\d{2}:\d{2}) à (\d{2}:\d{2})');
        final Match? match = reg.firstMatch(horaires);
        if (match != null) {
          final debutMatin = _parseTime(match.group(1)!);
          final finMatin = _parseTime(match.group(2)!);
          final debutAprem = _parseTime(match.group(3)!);
          final finAprem = _parseTime(match.group(4)!);

          heureEntreePrev = debutMatin;
          heureSortieMidi = finMatin;
          heureEntreeApresMidi = debutAprem;
          heureSortiePrev = finAprem;

          final dureeMatin = finMatin.hour * 60 + finMatin.minute - debutMatin.hour * 60 - debutMatin.minute;
          final dureeAprem = finAprem.hour * 60 + finAprem.minute - debutAprem.hour * 60 - debutAprem.minute;
          dureeTravailPrev = Duration(minutes: dureeMatin + dureeAprem);
        }
      }
    } catch (e) {
      print("Erreur lecture entreprise: $e");
      // Valeurs par défaut
      heureEntreePrev = const TimeOfDay(hour: 8, minute: 0);
      heureSortiePrev = const TimeOfDay(hour: 18, minute: 0);
      dureeTravailPrev = const Duration(hours: 8);
    }
    setState(() {});
  }

  TimeOfDay _parseTime(String timeStr) {
    final parts = timeStr.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  Future<void> fetchPointages() async {
    final dateStr = selectedDate.toIso8601String().substring(0, 10);
    final nom = nomRecherche.trim();
    final cin = cinRecherche.trim();

    if (nom.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Le nom de l'employé est obligatoire")),
      );
      return;
    }

    try {
      List<Pointage> data;
      if (cin.isNotEmpty) {
        data = await _dbHelper.getPointagesByNomCinAndDate(nom, cin, dateStr);
      } else {
        data = await _dbHelper.getPointagesByNomAndDate(nom, dateStr);
      }

      setState(() {
        pointages = data;
      });

      if (data.isNotEmpty) {
        calculerStatistiques();
      } else {
        setState(() {
          heureEntree = null;
          heureSortie = null;
          dureeTravail = Duration.zero;
          retard = Duration.zero;
        });
      }
    } catch (e) {
      setState(() {
        pointages = [];
        heureEntree = null;
        heureSortie = null;
        dureeTravail = Duration.zero;
        retard = Duration.zero;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur récupération pointages: $e")),
      );
    }
  }

  void calculerStatistiques() {
    if (pointages.isEmpty) return;

    final sorted = pointages.map((p) => DateTime.parse(p.horodatage)).toList()..sort();
    Duration totalTravail = Duration.zero;
    DateTime? derniereEntree;

    for (var dt in sorted) {
      final type = pointages.firstWhere((p) => DateTime.parse(p.horodatage) == dt).type;

      if (type.toLowerCase() == 'entrée') {
        derniereEntree = dt;
      } else if (type.toLowerCase() == 'sortie' && derniereEntree != null) {
        totalTravail += dt.difference(derniereEntree);
        derniereEntree = null;
      }
    }

    final premiereEntree = sorted.first;
    final derniereSortie = sorted.last;

    // Calcul du retard
    final heureLimite = DateTime(
      premiereEntree.year,
      premiereEntree.month,
      premiereEntree.day,
      heureEntreePrev?.hour ?? 8,
      heureEntreePrev?.minute ?? 0,
    );

    final retardMinutes = premiereEntree.isAfter(heureLimite)
        ? premiereEntree.difference(heureLimite).inMinutes
        : 0;

    setState(() {
      heureEntree = TimeOfDay.fromDateTime(premiereEntree);
      heureSortie = TimeOfDay.fromDateTime(derniereSortie);
      dureeTravail = totalTravail;
      retard = Duration(minutes: retardMinutes);
    });
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      fetchPointages();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.employe.role.toLowerCase().contains('admin')) {
      return Scaffold(
        appBar: AppBar(title: const Text("Analyse des Présences")),
        body: const Center(
          child: Text(
            "Accès refusé\nCette page est réservée aux administrateurs.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Colors.red),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Analyse des Présences"),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_today), onPressed: _selectDate),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: "Nom de l'employé",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              onChanged: (value) => nomRecherche = value,
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: "CIN de l'employé (obligatoire si doublon)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.credit_card),
              ),
              onChanged: (value) => cinRecherche = value,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.search),
              label: const Text("Analyser"),
              onPressed: fetchPointages,
            ),
            const SizedBox(height: 24),
            if (pointages.isEmpty)
              const Text("Aucun pointage trouvé.", style: TextStyle(color: Colors.grey))
            else
              Expanded(
                child: ListView(
                  children: [
                    ListTile(
                      title: const Text("📅 Date", style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(DateFormat('dd/MM/yyyy').format(selectedDate)),
                    ),
                    ListTile(
                      title: const Text("👤 Employé", style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("$nomRecherche (CIN: $cinRecherche)"),
                    ),
                    ListTile(
                      title: const Text("🕐 Entrée", style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(heureEntree?.format(context) ?? "-"),
                    ),
                    ListTile(
                      title: const Text("🏁 Sortie", style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(heureSortie?.format(context) ?? "-"),
                    ),
                    ListTile(
                      title: const Text("⌛ Durée travaillée", style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${dureeTravail.inHours}h ${dureeTravail.inMinutes.remainder(60)}min"),
                    ),
                    if (retard.inMinutes > 0)
                      ListTile(
                        title: const Text("⚠️ Retard", style: TextStyle(color: Colors.orange)),
                        subtitle: Text("${retard.inMinutes} minutes"),
                      )
                    else
                      ListTile(
                        title: const Text("✅ Aucun retard", style: TextStyle(color: Colors.green)),
                      ),
                    ListTile(
                      title: const Text("🎯 Durée prévue", style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${dureeTravailPrev.inHours}h ${dureeTravailPrev.inMinutes.remainder(60)}min"),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
