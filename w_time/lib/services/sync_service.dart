import 'package:w_time/models/employe.dart';
import 'package:w_time/models/pointage.dart';
import 'package:w_time/services/api_service.dart';
import 'package:w_time/services/database_helper.dart';

class SyncService {
  final DatabaseHelper dbHelper = DatabaseHelper();
  final ApiService _apiService = ApiService();

  Future<void> syncPointages(String codePin) async {
    try {
      final List<Pointage> remotePointages = await _apiService.fetchPointages(codePin);
      await dbHelper.clearPointagesFor(codePin); // ← bon
      for (var p in remotePointages) {
        await dbHelper.insertPointage(p);
      }
    } catch (e) {
      print("Erreur synchronisation pointages : $e");
    }
  }

  Future<void> syncAllEmployes() async {
    try {
      final List<Employe> remoteEmployes = await _apiService.fetchAllEmployes();
      await dbHelper.clearEmployes();
      for (var e in remoteEmployes) {
        await dbHelper.insertEmploye(e);
      }
    } catch (e) {
      print("Erreur synchronisation employés : $e");
    }
  }

}
