    class Pointage {
    final int? id;
    final String nom;
    final String? cin;
    final String type;
    final String horodatage;
    final String? codePin;


    Pointage({
    this.id,
    required this.nom,
        this.cin,
    required this.type,
    required this.horodatage,
    this.codePin,

    });

    factory Pointage.fromJson(Map<String, dynamic> json) => Pointage(
        id: json['id'],
        nom: json['nom'],
        type: json['type'],
        horodatage: json['horodatage'],
        codePin: json['codePin'] ?? json['code_pin'],
        cin: json['cin'],
    );

    Map<String, dynamic> toJson() => {
    'id': id,
    'nom': nom,
    'type': type,
    'horodatage': horodatage,
    'codePin': codePin,
    'cin':cin,
    };
    }