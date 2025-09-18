// lib/models/entreprise.dart

class Entreprise {
  final int id;
  final String nom;
  final String fondateur;
  final String email;
  final String telephone;
  final String logoPath;
  final String joursTravail;
  final String heuresTravail;

  Entreprise({
    required this.id,
    required this.nom,
    required this.fondateur,
    required this.email,
    required this.telephone,
    required this.logoPath,
    required this.joursTravail,
    required this.heuresTravail,
  });

  factory Entreprise.fromMap(Map<String, dynamic> map) {
    return Entreprise(
      id: map['id'],
      nom: map['nom'],
      fondateur: map['fondateur'],
      email: map['email'],
      telephone: map['telephone'],
      logoPath: map['logoPath'],
      // ✅ Utilisez le nom exact de la colonne SQL
      joursTravail: map['jours_travail'] ?? map['joursTravail'] ?? '',
      heuresTravail: map['heures_travail'] ?? map['heuresTravail'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'fondateur': fondateur,
      'email': email,
      'telephone': telephone,
      'logoPath': logoPath,
      // ✅ Utilisez le nom exact de la colonne SQL
      'jours_travail': joursTravail,
      'heures_travail': heuresTravail,
    };
  }
}