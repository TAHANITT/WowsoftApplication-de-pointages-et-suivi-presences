import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/pointage.dart';
import '../models/employe.dart';
import '../models/entreprise.dart';
import '../models/demande.dart';
import '../models/profil.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  // ✅ Augmente la version à 3 pour forcer onUpgrade
  static const int _dbVersion = 3;
  static const String _dbName = 'app.db';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), _dbName);
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        // Création initiale des tables
        await db.execute('''
          CREATE TABLE pointages (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT,
            cin TEXT,
            type TEXT,
            horodatage TEXT,
            codePin TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE employes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT,
            cin TEXT,
            role TEXT,
            codePin TEXT UNIQUE
          )
        ''');

        // lib/services/database_helper.dart

        await db.execute('''
    CREATE TABLE entreprise (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT,
        fondateur TEXT,
        email TEXT,
        telephone TEXT,
        logoPath TEXT,
        jours_travail TEXT,
        heures_travail TEXT
    )
''');

        // ✅ Ajout de la table demandes
        await db.execute('''
        CREATE TABLE demandes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          type TEXT,
          sujet TEXT,
          message TEXT,
          dateSoumission TEXT,
          statut TEXT,
          nomEmploye TEXT,
          cinEmploye TEXT,
          dateDebut TEXT,
          dateFin TEXT,
          justification TEXT,
          fichierPath TEXT
        )
      ''');
        await db.execute('''
        CREATE TABLE profils (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          codePin TEXT UNIQUE NOT NULL,
          prenom TEXT,
          telephone TEXT,
          typeContrat TEXT,
          adresse TEXT,
          dateNaissance TEXT,
          poste TEXT,
          photoPath TEXT,
          FOREIGN KEY (codePin) REFERENCES employes(codePin)
        )
      ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Version 1 → 2 : ajout du champ cin
          await db.execute('ALTER TABLE pointages ADD COLUMN cin TEXT');
          await db.execute('ALTER TABLE employes ADD COLUMN cin TEXT');
        }

        if (oldVersion < 3) {
          await db.execute('ALTER TABLE demandes ADD COLUMN justification TEXT');
          await db.execute('ALTER TABLE demandes ADD COLUMN fichierPath TEXT');}
          if (oldVersion < 4) {
          await db.execute('''
          CREATE TABLE IF NOT EXISTS profils (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            codePin TEXT UNIQUE NOT NULL,
            prenom TEXT,
            telephone TEXT,
            typeContrat TEXT,
            adresse TEXT,
            dateNaissance TEXT,
            poste TEXT,
            photoPath TEXT
          )
        ''');
        }
      },
    );
  }

  // --- POINTAGES ---
  Future<void> insertPointage(Pointage pointage) async {
    final db = await database;
    await db.insert(
      'pointages',
      pointage.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Pointage>> getAllPointages() async {
    final db = await database;
    final maps = await db.query('pointages', orderBy: 'horodatage DESC');
    return maps.map((e) => Pointage.fromJson(e)).toList();
  }

  Future<List<Pointage>> getPointagesByNom(String nom) async {
    final db = await database;
    final maps = await db.query(
      'pointages',
      where: 'nom = ?',
      whereArgs: [nom],
      orderBy: 'horodatage DESC',
    );
    return maps.map((e) => Pointage.fromJson(e)).toList();
  }

  Future<List<Pointage>> getPointagesByNomAndCin(String nom, String cin) async {
    final db = await database;
    final maps = await db.query(
      'pointages',
      where: 'nom = ? AND cin = ?',
      whereArgs: [nom, cin],
      orderBy: 'horodatage DESC',
    );
    return maps.map((e) => Pointage.fromJson(e)).toList();
  }

  Future<List<Pointage>> getPointagesByNomAndDate(String nom, String date) async {
    final db = await database;
    final maps = await db.rawQuery(
      '''
      SELECT * FROM pointages
      WHERE LOWER(nom) = LOWER(?) AND DATE(horodatage) = ?
      ORDER BY horodatage ASC
      ''',
      [nom, date],
    );
    return maps.map((e) => Pointage.fromJson(e)).toList();
  }

  Future<List<Pointage>> getPointagesByCinAndDate(String? cin, String date) async {
    final db = await database;
    if (cin == null || cin.isEmpty) {
      final maps = await db.rawQuery(
        '''
      SELECT * FROM pointages
      WHERE substr(horodatage, 1, 10) = ?
      ORDER BY horodatage ASC
      ''',
        [date],
      );
      return maps.map((e) => Pointage.fromJson(e)).toList();
    } else {
      final maps = await db.rawQuery(
        '''
      SELECT * FROM pointages
      WHERE (cin = ? OR cin IS NULL OR cin = '')
      AND substr(horodatage, 1, 10) = ?
      ORDER BY horodatage ASC
      ''',
        [cin, date],
      );
      return maps.map((e) => Pointage.fromJson(e)).toList();
    }
  }

  Future<List<Pointage>> getPointagesForEmploye(Employe employe) async {
    final db = await database;

    if (employe.role.toLowerCase() == 'admin') {
      final maps = await db.query('pointages', orderBy: 'horodatage DESC');
      return maps.map((e) => Pointage.fromJson(e)).toList();
    }

    if (employe.cin != null && employe.cin!.isNotEmpty) {
      final maps = await db.query(
        'pointages',
        where: 'nom = ? AND cin = ?',
        whereArgs: [employe.nom, employe.cin],
        orderBy: 'horodatage DESC',
      );
      return maps.map((e) => Pointage.fromJson(e)).toList();
    }

    // ✅ Filtre par codePin si cin est vide
    final maps = await db.query(
      'pointages',
      where: 'codePin = ?',
      whereArgs: [employe.codePin],
      orderBy: 'horodatage DESC',
    );
    return maps.map((e) => Pointage.fromJson(e)).toList();
  }

  Future<void> clearPointages() async {
    final db = await database;
    await db.delete('pointages');
  }

  Future<void> clearPointagesFor(String codePin) async {
    final db = await database;
    await db.delete('pointages', where: 'codePin = ?', whereArgs: [codePin]);
  }

  Future<void> clearPointagesForNom(String nom) async {
    final db = await database;
    await db.delete('pointages', where: 'nom = ?', whereArgs: [nom]);
  }

  // --- EMPLOYES ---
  Future<void> insertEmploye(Employe employe) async {
    final db = await database;
    await db.insert(
      'employes',
      employe.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Employe?> getEmployeByCodePin(String codePin) async {
    final db = await database;
    final maps = await db.query(
      'employes',
      where: 'codePin = ?',
      whereArgs: [codePin],
    );
    if (maps.isNotEmpty) {
      return Employe.fromJson(maps.first);
    }
    return null;
  }

  Future<void> clearEmployes() async {
    final db = await database;
    await db.delete('employes');
  }

  // --- ENTREPRISE ---
  Future<Entreprise?> getEntreprise() async {
    final db = await database;
    final result = await db.query('entreprise');
    if (result.isNotEmpty) return Entreprise.fromMap(result.first);
    return null;
  }

  Future<int> insertEntreprise(Entreprise entreprise) async {
    final db = await database;
    return await db.insert('entreprise', entreprise.toMap());
  }

  Future<int> updateEntreprise(Entreprise entreprise) async {
    final db = await database;
    return await db.update(
      'entreprise',
      entreprise.toMap(),
      where: 'id = ?',
      whereArgs: [entreprise.id],
    );
  }

  // --- DEMANDES ---


  Future<List<Demande>> getAllDemandes() async {
    final db = await database;
    final maps = await db.query('demandes', orderBy: 'dateSoumission DESC');
    return maps.map((e) => Demande.fromJson(e)).toList();
  }

  Future<void> updateDemande(Demande demande) async {
    final db = await database;
    await db.update('demandes', demande.toJson(), where: 'id = ?', whereArgs: [demande.id]);
  }

  // --- UTILITAIRES ---
  Future<List<Pointage>> getPointagesByNomCinAndDate(String nom, String? cin, String date) async {
    final db = await database;
    List<Map<String, dynamic>> maps;

    if (cin != null && cin.isNotEmpty) {
      maps = await db.rawQuery('''
        SELECT * FROM pointages 
        WHERE nom = ? AND cin = ? AND DATE(horodatage) = ?
        ORDER BY horodatage ASC
      ''', [nom, cin, date]);
    } else {
      maps = await db.rawQuery('''
        SELECT * FROM pointages 
        WHERE nom = ? AND DATE(horodatage) = ?
        ORDER BY horodatage ASC
      ''', [nom, date]);
    }

    return maps.map((e) => Pointage.fromJson(e)).toList();
  }

  Future<List<Pointage>> getPointagesByCodePin(String codePin) async {
    final db = await database;
    final maps = await db.query(
      'pointages',
      where: 'codePin = ?',
      whereArgs: [codePin],
      orderBy: 'horodatage DESC',
    );
    return maps.map((e) => Pointage.fromJson(e)).toList();
  }


  Future<List<Demande>> getDemandesByNom(String nom) async {
    final db = await database;
    final maps = await db.query('demandes', where: 'nomEmploye = ?', whereArgs: [nom], orderBy: 'dateSoumission DESC');
    return maps.map((e) => Demande.fromJson(e)).toList();
  }
  Future<List<Demande>> getDemandesEnAttente() async {
    final db = await database;
    final maps = await db.query(
      'demandes',
      where: 'statut = ?',
      whereArgs: ['en_attente'],
      orderBy: 'dateSoumission DESC',
    );
    return maps.map((e) => Demande.fromJson(e)).toList();
  }
  // --- PROFILS ---

  Future<void> insertProfil(Profil profil) async {
    final db = await database;
    await db.insert('profils', profil.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Profil?> getProfilByCodePin(String codePin) async {
    final db = await database;
    final maps = await db.query('profils', where: 'codePin = ?', whereArgs: [codePin]);
    return maps.isNotEmpty ? Profil.fromJson(maps.first) : null;
  }
  Future<List<Profil>> getAllProfils() async {
    final db = await database;
    final maps = await db.query('profils');
    return maps.map((e) => Profil.fromJson(e)).toList();
  }

  Future<void> updateProfil(Profil profil) async {
    final db = await database;
    await db.update('profils', profil.toJson(), where: 'codePin = ?', whereArgs: [profil.codePin]);
  }

  Future<void> deleteProfil(String codePin) async {
    final db = await database;
    await db.delete('profils', where: 'codePin = ?', whereArgs: [codePin]);
  }
  // lib/services/database_helper.dart

  Future<List<Pointage>> getPointagesByCodePinAndDate(String codePin, String date) async {
    final db = await database;
    final maps = await db.rawQuery('''
    SELECT * FROM pointages 
    WHERE codePin = ? AND DATE(horodatage) = ?
    ORDER BY horodatage DESC
  ''', [codePin, date]);
    return maps.map((e) => Pointage.fromJson(e)).toList();
  }
  /// Efface toutes les demandes liées à un code PIN
  Future<void> clearDemandesFor(String codePin) async {
    final db = await database;
    await db.delete(
      'demandes',
      where: 'codePin = ?',
      whereArgs: [codePin],
    );
  }

  Future<void> insertDemande(Demande demande) async {
    final db = await database;
    await db.insert('demandes', demande.toJson());
  }
  // lib/services/database_helper.dart

  Future<void> deleteDemande(int id) async {
    final db = await database;
    await db.delete('demandes', where: 'id = ?', whereArgs: [id]);
  }
  Future<List<Employe>> getAllEmployes() async {
    final db = await database;
    final maps = await db.query('employes');
    return maps.map((e) => Employe.fromJson(e)).toList();
  }
  Future<void> deleteEmployeByCodePin(String codePin) async {
    final db = await database;
    // Supprime l'employé et son profil
    await db.delete('employes', where: 'codePin = ?', whereArgs: [codePin]);
    await db.delete('profils', where: 'codePin = ?', whereArgs: [codePin]);
  }

  Future<List<Pointage>> getPointages() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('pointages');

    return List.generate(maps.length, (i) {
      return Pointage(
        id: maps[i]['id'],
        nom: maps[i]['nom'],
        cin: maps[i]['cin'],
        type: maps[i]['type'],
        horodatage: maps[i]['horodatage'],
        codePin: maps[i]['codePin'] ?? maps[i]['code_pin'],
      );
    });
  }


}