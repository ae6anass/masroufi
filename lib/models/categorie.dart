/// Modèle Categorie conforme au diagramme de classes UML.
class Categorie {
  final int id;
  String nom;
  String iconeCode;
  String couleurHex;
  bool estProvision;
  bool estPredefinie;
  double? plafondMensuel;
  bool alerteActivee;

  Categorie({
    required this.id,
    required this.nom,
    required this.iconeCode,
    required this.couleurHex,
    required this.estProvision,
    required this.estPredefinie,
    this.plafondMensuel,
    this.alerteActivee = true,
  });

  Categorie copyWith({
    int? id,
    String? nom,
    String? iconeCode,
    String? couleurHex,
    bool? estProvision,
    bool? estPredefinie,
    double? plafondMensuel,
    bool? alerteActivee,
  }) {
    return Categorie(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      iconeCode: iconeCode ?? this.iconeCode,
      couleurHex: couleurHex ?? this.couleurHex,
      estProvision: estProvision ?? this.estProvision,
      estPredefinie: estPredefinie ?? this.estPredefinie,
      plafondMensuel: plafondMensuel ?? this.plafondMensuel,
      alerteActivee: alerteActivee ?? this.alerteActivee,
    );
  }
}
