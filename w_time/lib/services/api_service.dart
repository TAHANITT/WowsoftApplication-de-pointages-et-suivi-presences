/*
import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/employe.dart';
import '../models/pointage.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.1.175:5000/api';

  Future<Employe?> login(String codePin) async {
    try {
      final response = await http
          .post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'code_pin': codePin}),
      )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return Employe.fromJson({
          'nom': json['nom'],
          'role': json['role'],
          'cin': json['cin'],
          'codePin': json['codePin'] ?? codePin,
        });
      }
    } on TimeoutException {
      print("⏰ Timeout API login dépassé");
    } catch (e) {
      print("❌ Erreur login API : $e");
    }
    return null;
  }
  Future<List<Pointage>> fetchPointages(String codePin) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/pointages?code_pin=$codePin'))

          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        List jsonList = jsonDecode(response.body);
        return jsonList.map((e) => Pointage.fromJson(e)).toList();
      } else {
        throw Exception('Échec de chargement des pointages');
      }
    } on TimeoutException {
      print("⏰ Timeout fetchPointages dépassé");
    } catch (e) {
      print("❌ Erreur fetchPointages API : $e");
    }
    return [];
  }

  Future<List<Employe>> fetchAllEmployes() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/employes'))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        List jsonList = jsonDecode(response.body);
        return jsonList.map((e) => Employe.fromJson(e)).toList();
      } else {
        throw Exception('Échec de chargement des employés');
      }
    } on TimeoutException {
      print("⏰ Timeout fetchAllEmployes dépassé");
    } catch (e) {
      print("❌ Erreur fetchAllEmployes : $e");
    }
    return [];
  }
}

*/
import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/employe.dart';
import '../models/pointage.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.1.147:5000/api';

  Future<Employe?> login(String codePin) async {
    try {
      final response = await http
          .post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'code_pin': codePin}),
      )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return Employe.fromJson({
          'nom': json['nom'],
          'role': json['role'],
          'cin': json['cin'],
          'codePin': json['codePin'] ?? codePin,
        });
      }
    } on TimeoutException {
      print("⏰ Timeout API login dépassé");
    } catch (e) {
      print("❌ Erreur login API : $e");
    }
    return null;
  }
  Future<List<Pointage>> fetchPointages(String codePin) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/pointages?code_pin=$codePin'))

          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        List jsonList = jsonDecode(response.body);
        return jsonList.map((e) => Pointage.fromJson(e)).toList();
      } else {
        throw Exception('Échec de chargement des pointages');
      }
    } on TimeoutException {
      print("⏰ Timeout fetchPointages dépassé");
    } catch (e) {
      print("❌ Erreur fetchPointages API : $e");
    }
    return [];
  }

  Future<List<Employe>> fetchAllEmployes() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/employes'))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        List jsonList = jsonDecode(response.body);
        return jsonList.map((e) => Employe.fromJson(e)).toList();
      } else {
        throw Exception('Échec de chargement des employés');
      }
    } on TimeoutException {
      print("⏰ Timeout fetchAllEmployes dépassé");
    } catch (e) {
      print("❌ Erreur fetchAllEmployes : $e");
    }
    return [];
  }
  Future<bool> createEmploye(Employe employe) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/employes'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nom': employe.nom,
          'code_pin': employe.codePin,
          'role': employe.role,
          'cin': employe.cin,
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('❌ Erreur createEmploye API : $e');
      return false;
    }
  }


  Future<bool> deleteEmploye(String codePin) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/employes/$codePin'),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Erreur deleteEmploye API : $e');
      return false;
    }
  }


  }




