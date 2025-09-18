class Employe {
  final String nom;
  final String? cin;  // Ajout champ CIN optionnel
  final String role;
  final String codePin;

  Employe({
    required this.nom,
    this.cin,
    required this.role,
    required this.codePin,

  });

  factory Employe.fromJson(Map<String, dynamic> json) => Employe(
    nom: json['nom'],
    cin: json['cin'],
    role: json['role'],
    codePin: json['codePin'] ?? json['code_pin'] ?? '', // ← Accepte les deux
  );

  Map<String, dynamic> toJson() => {
    'nom': nom,
    'cin': cin,
    'role': role,
    'codePin': codePin,

  };
  }