import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EmployeListTest extends StatefulWidget {
  @override
  _EmployeListTestState createState() => _EmployeListTestState();
}

class _EmployeListTestState extends State<EmployeListTest> {
  List<dynamic> employes = [];
  bool isLoading = true;
  String error = '';

  @override
  void initState() {
    super.initState();
    fetchEmployes();
  }

  Future<void> fetchEmployes() async {
    const url = 'http://192.168.1.175:5000/api/employes';  // Remplace par ton IP
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        setState(() {
          employes = json.decode(response.body);
          isLoading = false;
        });
      } else {
        setState(() {
          error = 'Erreur API : ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Erreur : $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return Center(child: CircularProgressIndicator());

    if (error.isNotEmpty) return Center(child: Text(error));

    if (employes.isEmpty) return Center(child: Text('Aucun employé trouvé'));

    return ListView.builder(
      itemCount: employes.length,
      itemBuilder: (context, index) {
        final employe = employes[index];
        return ListTile(
          leading: CircleAvatar(
            child: Text(employe['nom'][0].toUpperCase()),
          ),
          title: Text(employe['nom']),
          subtitle: Text('ID: ${employe['id']}'),
        );
      },
    );
  }
}
