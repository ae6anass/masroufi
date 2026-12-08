import 'enums.dart';

/// Versement effectué vers un objectif financier.
class ContributionObjectif {
  final int id;
  final double montant;
  final DateTime date;
  final String auteurUserId;
  final String auteurNom;
  final String? note;

  ContributionObjectif({
    required this.id,
    required this.montant,
    required this.date,
    required this.auteurUserId,
    required this.auteurNom,
    this.note,
  });
}

/// Objectif d'épargne ou d'achat (voyage, voiture, maison, etc.).
class ObjectifFinancier {
  final int id;
  String titre;
  TypeObjectif type;
  double montantCible;
  double montantActuel;
  DateTime dateEcheance;
  String iconeCode;
  String couleurHex;
  bool estPartageFoyer;
  final String proprietaireUserId;
  List<ContributionObjectif> contributions;

  ObjectifFinancier({
    required this.id,
    required this.titre,
    required this.type,
    required this.montantCible,
    this.montantActuel = 0,
    required this.dateEcheance,
    required this.iconeCode,
    required this.couleurHex,
    this.estPartageFoyer = false,
    required this.proprietaireUserId,
    List<ContributionObjectif>? contributions,
  }) : contributions = contributions ?? [];

  double get progression {
    if (montantCible <= 0) return 0;
    return (montantActuel / montantCible).clamp(0.0, 1.0);
  }

  int get pourcentage => (progression * 100).round();

  double get montantRestant =>
      (montantCible - montantActuel).clamp(0.0, double.infinity);

  bool get estAtteint => montantActuel >= montantCible && montantCible > 0;

  static String labelForType(TypeObjectif type) {
    switch (type) {
      case TypeObjectif.VOYAGE:
        return 'Voyage';
      case TypeObjectif.VOITURE:
        return 'Voiture';
      case TypeObjectif.MAISON:
        return 'Maison';
      case TypeObjectif.ACHAT:
        return 'Achat';
      case TypeObjectif.MARIAGE:
        return 'Mariage';
      case TypeObjectif.ETUDES:
        return 'Études';
      case TypeObjectif.EPARGNE:
        return 'Épargne';
      case TypeObjectif.AUTRE:
        return 'Autre';
    }
  }

  static String defaultIconForType(TypeObjectif type) {
    switch (type) {
      case TypeObjectif.VOYAGE:
        return 'plane';
      case TypeObjectif.VOITURE:
        return 'car';
      case TypeObjectif.MAISON:
        return 'building-2';
      case TypeObjectif.ACHAT:
        return 'laptop';
      case TypeObjectif.MARIAGE:
        return 'heart';
      case TypeObjectif.ETUDES:
        return 'graduation-cap';
      case TypeObjectif.EPARGNE:
        return 'piggy-bank';
      case TypeObjectif.AUTRE:
        return 'trophy';
    }
  }

  ObjectifFinancier copyWith({
    int? id,
    String? titre,
    TypeObjectif? type,
    double? montantCible,
    double? montantActuel,
    DateTime? dateEcheance,
    String? iconeCode,
    String? couleurHex,
    bool? estPartageFoyer,
    String? proprietaireUserId,
    List<ContributionObjectif>? contributions,
  }) {
    return ObjectifFinancier(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      type: type ?? this.type,
      montantCible: montantCible ?? this.montantCible,
      montantActuel: montantActuel ?? this.montantActuel,
      dateEcheance: dateEcheance ?? this.dateEcheance,
      iconeCode: iconeCode ?? this.iconeCode,
      couleurHex: couleurHex ?? this.couleurHex,
      estPartageFoyer: estPartageFoyer ?? this.estPartageFoyer,
      proprietaireUserId: proprietaireUserId ?? this.proprietaireUserId,
      contributions: contributions ?? List.from(this.contributions),
    );
  }
}
