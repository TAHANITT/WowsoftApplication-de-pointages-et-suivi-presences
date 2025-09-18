

class Profil {
  final int? id;
  final String codePin; // Clé étrangère vers Employe
  final String? prenom;
  final String? telephone;
  final String? typeContrat;
  final String? adresse;
  final String? dateNaissance;
  final String? poste;
  final String? photoPath;

  Profil({
    this.id,
    required this.codePin,
    this.prenom,
    this.telephone,
    this.typeContrat,
    this.adresse,
    this.dateNaissance,
    this.poste,
    this.photoPath,
  });

  factory Profil.fromJson(Map<String, dynamic> json) => Profil(
    id: json['id'],
    codePin: json['codePin'],
    prenom: json['prenom'],
    telephone: json['telephone'],
    typeContrat: json['typeContrat'],
    adresse: json['adresse'],
    dateNaissance: json['dateNaissance'],
    poste: json['poste'],
    photoPath: json['photoPath'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'codePin': codePin,
    'prenom': prenom,
    'telephone': telephone,
    'typeContrat': typeContrat,
    'adresse': adresse,
    'dateNaissance': dateNaissance,
    'poste': poste,
    'photoPath': photoPath,
  };

  Profil copyWith({
    String? prenom,
    String? telephone,
    String? typeContrat,
    String? adresse,
    String? dateNaissance,
    String? poste,
    String? photoPath,
  }) {
    return Profil(
      id: id,
      codePin: codePin,
      prenom: prenom ?? this.prenom,
      telephone: telephone ?? this.telephone,
      typeContrat: typeContrat ?? this.typeContrat,
      adresse: adresse ?? this.adresse,
      dateNaissance: dateNaissance ?? this.dateNaissance,
      poste: poste ?? this.poste,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}