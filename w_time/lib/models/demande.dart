// lib/models/demande.dart

class Demande {
  final int? id;
  final String type;
  final String sujet;
  final String message;
  final DateTime dateSoumission;
  final String statut;
  final String nomEmploye;
  final String? cinEmploye;
  final DateTime? dateDebut;
  final DateTime? dateFin;
  final String? justification;
  final String? fichierPath; // ✅ Chemin vers le fichier

  Demande({
    this.id,
    required this.type,
    required this.sujet,
    required this.message,
    required this.dateSoumission,
    required this.statut,
    required this.nomEmploye,
    this.cinEmploye,
    this.dateDebut,
    this.dateFin,
    this.justification,
    this.fichierPath,
  });

  factory Demande.fromJson(Map<String, dynamic> json) => Demande(
    id: json['id'],
    type: json['type'],
    sujet: json['sujet'],
    message: json['message'],
    dateSoumission: DateTime.parse(json['dateSoumission']),
    statut: json['statut'],
    nomEmploye: json['nomEmploye'],
    cinEmploye: json['cinEmploye'],
    dateDebut: json['dateDebut'] != null ? DateTime.parse(json['dateDebut']) : null,
    dateFin: json['dateFin'] != null ? DateTime.parse(json['dateFin']) : null,
    justification: json['justification'],
    fichierPath: json['fichierPath'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'sujet': sujet,
    'message': message,
    'dateSoumission': dateSoumission.toIso8601String(),
    'statut': statut,
    'nomEmploye': nomEmploye,
    'cinEmploye': cinEmploye,
    'dateDebut': dateDebut?.toIso8601String(),
    'dateFin': dateFin?.toIso8601String(),
    'justification': justification,
    'fichierPath': fichierPath,
  };

  Demande copyWith({String? statut, String? justification}) {
    return Demande(
      id: id,
      type: type,
      sujet: sujet,
      message: message,
      dateSoumission: dateSoumission,
      statut: statut ?? this.statut,
      nomEmploye: nomEmploye,
      cinEmploye: cinEmploye,
      dateDebut: dateDebut,
      dateFin: dateFin,
      justification: justification ?? this.justification,
      fichierPath: fichierPath,
    );
  }
}