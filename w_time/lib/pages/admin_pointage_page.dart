
/*
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/pointage.dart';
import '../services/database_helper.dart';

class AdminPointagePage extends StatefulWidget {
  const AdminPointagePage({Key? key}) : super(key: key);

  @override
  _AdminPointagePageState createState() => _AdminPointagePageState();
}

class _AdminPointagePageState extends State<AdminPointagePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _cinController = TextEditingController();
  final TextEditingController _horodatageController = TextEditingController();
  final List<String> _types = ['entrée', 'sortie'];
  String _typeSelectionne = 'entrée';

  DateTime _dateSelectionnee = DateTime.now();

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateSelectionnee,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _dateSelectionnee = picked;
        _horodatageController.text = DateFormat('yyyy-MM-dd HH:mm:ss').format(picked);
      });
    }
  }

  Future<void> _ajouterPointage() async {
    final nom = _nomController.text.trim();
    final cin = _cinController.text.trim();
    final horodatage = _horodatageController.text.trim();
    final dateStr = horodatage.substring(0, 10);

    if (nom.isEmpty || horodatage.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nom et horodatage sont obligatoires")),
      );
      return;
    }

    // Vérifie si un pointage du même type existe déjà ce jour
    final existing = await _dbHelper.getPointagesByNomAndDate(nom, dateStr);
    final hasType = existing.any((p) => p.type.toLowerCase() == _typeSelectionne);

    if (hasType) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Un pointage de type '${_typeSelectionne}' existe déjà ce jour.")),
      );
      return;
    }

    final pointage = Pointage(
      nom: nom,
      cin: cin,
      type: _typeSelectionne,
      horodatage: horodatage,
    );

    await _dbHelper.insertPointage(pointage);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Pointage ajouté avec succès")),
    );

    _nomController.clear();
    _cinController.clear();
    _horodatageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ajouter un Pointage")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(labelText: "Nom de l'employé"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cinController,
              decoration: const InputDecoration(labelText: "CIN (optionnel)"),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _horodatageController,
                    decoration: const InputDecoration(labelText: "Horodatage"),
                    readOnly: true,
                  ),
                ),
                IconButton(icon: const Icon(Icons.calendar_today), onPressed: _selectDate),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _typeSelectionne,
              items: _types.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: (value) => setState(() => _typeSelectionne = value!),
              decoration: const InputDecoration(labelText: "Type"),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("Ajouter Pointage"),
              onPressed: _ajouterPointage,
            ),
          ],
        ),
      ),
    );
  }
}
*/
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/pointage.dart';
import '../services/database_helper.dart';

class AdminPointagePage extends StatefulWidget {
  const AdminPointagePage({Key? key}) : super(key: key);

  @override
  _AdminPointagePageState createState() => _AdminPointagePageState();
}

class _AdminPointagePageState extends State<AdminPointagePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _cinController = TextEditingController();
  final TextEditingController _horodatageController = TextEditingController();
  final List<String> _types = ['entrée', 'sortie'];
  String _typeSelectionne = 'entrée';

  DateTime _dateSelectionnee = DateTime.now();

  Future<void> _selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _dateSelectionnee,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (pickedDate != null) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_dateSelectionnee),
      );
      if (pickedTime != null) {
        setState(() {
          _dateSelectionnee = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
          _horodatageController.text = DateFormat('yyyy-MM-dd HH:mm:ss').format(_dateSelectionnee);
        });
      }
    }
  }

  Future<void> _ajouterPointage() async {
    final nom = _nomController.text.trim();
    final cin = _cinController.text.trim();
    final horodatage = _horodatageController.text.trim();
    final dateStr = horodatage.substring(0, 10);

    if (nom.isEmpty || horodatage.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nom et horodatage sont obligatoires")),
      );
      return;
    }

    // Vérifie si un pointage du même type existe déjà ce jour
    final existing = await _dbHelper.getPointagesByNomAndDate(nom, dateStr);
    final hasType = existing.any((p) => p.type.toLowerCase() == _typeSelectionne);

    if (hasType) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Un pointage de type '${_typeSelectionne}' existe déjà ce jour.")),
      );
      return;
    }

    final pointage = Pointage(
      nom: nom,
      cin: cin,
      type: _typeSelectionne,
      horodatage: horodatage,
    );

    await _dbHelper.insertPointage(pointage);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Pointage ajouté avec succès")),
    );

    _nomController.clear();
    _cinController.clear();
    _horodatageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ajouter un Pointage")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(labelText: "Nom de l'employé"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cinController,
              decoration: const InputDecoration(labelText: "CIN (optionnel)"),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _horodatageController,
                    decoration: const InputDecoration(labelText: "Horodatage"),
                    readOnly: true,
                  ),
                ),
                IconButton(icon: const Icon(Icons.calendar_today), onPressed: _selectDate),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _typeSelectionne,
              items: _types.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: (value) => setState(() => _typeSelectionne = value!),
              decoration: const InputDecoration(labelText: "Type"),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("Ajouter Pointage"),
              onPressed: _ajouterPointage,
            ),
          ],
        ),
      ),
    );
  }
}
