/// Modèle Depense conforme au diagramme de classes UML.
class Depense {
  final int id;
  double montant;
  String? description;
  DateTime date;
  int categorieId;
  final bool isDemo;
  final String? userId;
  final String? auteurNom;

  Depense({
    required this.id,
    required this.montant,
    this.description,
    required this.date,
    required this.categorieId,
    this.isDemo = false,
    this.userId,
    this.auteurNom,
  });

  Depense copyWith({
    int? id,
    double? montant,
    String? description,
    DateTime? date,
    int? categorieId,
    bool? isDemo,
    String? userId,
    String? auteurNom,
  }) {
    return Depense(
      id: id ?? this.id,
      montant: montant ?? this.montant,
      description: description ?? this.description,
      date: date ?? this.date,
      categorieId: categorieId ?? this.categorieId,
      isDemo: isDemo ?? this.isDemo,
      userId: userId ?? this.userId,
      auteurNom: auteurNom ?? this.auteurNom,
    );
  }
}
