import 'enums.dart';

/// Modèle Revenu conforme au diagramme de classes UML.
class Revenu {
  final int id;
  double montant;
  String source;
  TypeRevenu type;
  DateTime date;
  int mois;
  int annee;
  final String? userId;
  final String? auteurNom;

  Revenu({
    required this.id,
    required this.montant,
    required this.source,
    required this.type,
    required this.date,
    required this.mois,
    required this.annee,
    this.userId,
    this.auteurNom,
  });

  Revenu copyWith({
    int? id,
    double? montant,
    String? source,
    TypeRevenu? type,
    DateTime? date,
    int? mois,
    int? annee,
    String? userId,
    String? auteurNom,
  }) {
    return Revenu(
      id: id ?? this.id,
      montant: montant ?? this.montant,
      source: source ?? this.source,
      type: type ?? this.type,
      date: date ?? this.date,
      mois: mois ?? this.mois,
      annee: annee ?? this.annee,
      userId: userId ?? this.userId,
      auteurNom: auteurNom ?? this.auteurNom,
    );
  }
}
