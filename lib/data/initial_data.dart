import '../models/models.dart';

/// Données initiales réalistes marocaines (Août à Novembre 2026),
/// alignées sur le prototype Masroufi.
class InitialMasroufiData {
  InitialMasroufiData._();

  static const List<String> chartPaletteHex = [
    '#0D6E52',
    '#1F8A6B',
    '#E89B3C',
    '#D94E4E',
    '#3B82F6',
    '#8B5CF6',
    '#EC4899',
    '#14B8A6',
    '#F59E0B',
    '#6366F1',
    '#84CC16',
    '#F97316',
    '#06B6D4',
  ];

  static List<Categorie> createCategories() {
    return [
      // Courantes (8)
      Categorie(
        id: 1,
        nom: 'Nourriture',
        iconeCode: 'utensils',
        couleurHex: '#0D6E52',
        estProvision: false,
        estPredefinie: true,
        plafondMensuel: 2600,
        alerteActivee: true,
      ),
      Categorie(
        id: 2,
        nom: 'École',
        iconeCode: 'graduation-cap',
        couleurHex: '#1F8A6B',
        estProvision: false,
        estPredefinie: true,
        plafondMensuel: 1500,
        alerteActivee: true,
      ),
      Categorie(
        id: 3,
        nom: 'Loyer',
        iconeCode: 'building-2',
        couleurHex: '#E89B3C',
        estProvision: false,
        estPredefinie: true,
        plafondMensuel: 3500,
        alerteActivee: true,
      ),
      Categorie(
        id: 4,
        nom: 'Eau/Élec/Gaz',
        iconeCode: 'zap',
        couleurHex: '#3B82F6',
        estProvision: false,
        estPredefinie: true,
        plafondMensuel: 650,
        alerteActivee: true,
      ),
      Categorie(
        id: 5,
        nom: 'Diesel',
        iconeCode: 'fuel',
        couleurHex: '#8B5CF6',
        estProvision: false,
        estPredefinie: true,
        plafondMensuel: 1200,
        alerteActivee: true,
      ),
      Categorie(
        id: 6,
        nom: 'Hammam/Coiffeur',
        iconeCode: 'scissors',
        couleurHex: '#EC4899',
        estProvision: false,
        estPredefinie: true,
        plafondMensuel: 400,
        alerteActivee: false,
      ),
      Categorie(
        id: 7,
        nom: 'Femme',
        iconeCode: 'heart',
        couleurHex: '#D94E4E',
        estProvision: false,
        estPredefinie: true,
        plafondMensuel: 800,
        alerteActivee: true,
      ),
      Categorie(
        id: 8,
        nom: 'Cadeaux famille',
        iconeCode: 'gift',
        couleurHex: '#14B8A6',
        estProvision: false,
        estPredefinie: true,
        plafondMensuel: 500,
        alerteActivee: true,
      ),

      // Provisions mensualisées (5)
      Categorie(
        id: 9,
        nom: 'Huile/Miel',
        iconeCode: 'droplets',
        couleurHex: '#F59E0B',
        estProvision: true,
        estPredefinie: true,
        plafondMensuel: 300,
        alerteActivee: true,
      ),
      Categorie(
        id: 10,
        nom: 'Aïd/Voyages',
        iconeCode: 'plane',
        couleurHex: '#6366F1',
        estProvision: true,
        estPredefinie: true,
        plafondMensuel: 600,
        alerteActivee: true,
      ),
      Categorie(
        id: 11,
        nom: 'Auto',
        iconeCode: 'car',
        couleurHex: '#84CC16',
        estProvision: true,
        estPredefinie: true,
        plafondMensuel: 450,
        alerteActivee: true,
      ),
      Categorie(
        id: 12,
        nom: 'Imprévus',
        iconeCode: 'shield-alert',
        couleurHex: '#F97316',
        estProvision: true,
        estPredefinie: true,
        plafondMensuel: 500,
        alerteActivee: true,
      ),
      Categorie(
        id: 13,
        nom: 'Épargne',
        iconeCode: 'piggy-bank',
        couleurHex: '#06B6D4',
        estProvision: true,
        estPredefinie: true,
        plafondMensuel: 1200,
        alerteActivee: false,
      ),
    ];
  }

  static List<Revenu> createRevenus() {
    return [
      // Novembre 2026
      Revenu(
        id: 1,
        montant: 12000,
        source: 'Salaire mensuel',
        type: TypeRevenu.FIXE,
        date: DateTime(2026, 11, 1),
        mois: 11,
        annee: 2026,
      ),
      Revenu(
        id: 2,
        montant: 1500,
        source: 'Prime de performance',
        type: TypeRevenu.PONCTUEL,
        date: DateTime(2026, 11, 10),
        mois: 11,
        annee: 2026,
      ),
      // Octobre 2026
      Revenu(
        id: 3,
        montant: 12000,
        source: 'Salaire mensuel',
        type: TypeRevenu.FIXE,
        date: DateTime(2026, 10, 1),
        mois: 10,
        annee: 2026,
      ),
      Revenu(
        id: 4,
        montant: 800,
        source: 'Mission conseil',
        type: TypeRevenu.PONCTUEL,
        date: DateTime(2026, 10, 18),
        mois: 10,
        annee: 2026,
      ),
      // Septembre 2026
      Revenu(
        id: 5,
        montant: 12000,
        source: 'Salaire mensuel',
        type: TypeRevenu.FIXE,
        date: DateTime(2026, 9, 1),
        mois: 9,
        annee: 2026,
      ),
      // Août 2026
      Revenu(
        id: 6,
        montant: 12000,
        source: 'Salaire mensuel',
        type: TypeRevenu.FIXE,
        date: DateTime(2026, 8, 1),
        mois: 8,
        annee: 2026,
      ),
      Revenu(
        id: 7,
        montant: 2000,
        source: 'Prime congés été',
        type: TypeRevenu.PONCTUEL,
        date: DateTime(2026, 8, 5),
        mois: 8,
        annee: 2026,
      ),
    ];
  }

  static List<Depense> createDepenses() {
    int id = 1;
    Depense d(int catId, double montant, DateTime date, String desc) => Depense(
          id: id++,
          montant: montant,
          description: desc,
          date: date,
          categorieId: catId,
        );

    return [
      // Novembre 2026 (16 opérations)
      d(1, 680, DateTime(2026, 11, 23), 'Courses Marjane & Légumes Souk'),
      d(5, 450, DateTime(2026, 11, 21), 'Plein Afriquia Casablanca'),
      d(8, 650, DateTime(2026, 11, 19), 'Visite parents & pâtisseries'),
      d(4, 480, DateTime(2026, 11, 16), 'Lydec Eau & Électricité + Gaz'),
      d(6, 240, DateTime(2026, 11, 14), 'Hammam & Coiffeur'),
      d(7, 520, DateTime(2026, 11, 12), 'Soins & Shopping'),
      d(1, 890, DateTime(2026, 11, 10), 'Viande, volaille & épicerie'),
      d(5, 560, DateTime(2026, 11, 8), 'Trajet Rabat A/R + péage'),
      d(2, 1400, DateTime(2026, 11, 5), 'Frais scolarité & transport'),
      d(3, 3500, DateTime(2026, 11, 2), 'Loyer appartement'),
      d(9, 250, DateTime(2026, 11, 4), 'Provision huile d’olive & miel'),
      d(10, 500, DateTime(2026, 11, 3), 'Cagnotte Aïd & vacances'),
      d(11, 300, DateTime(2026, 11, 6), 'Provision assurance & vignette'),
      d(12, 200, DateTime(2026, 11, 9), 'Réserve santé & imprévus'),
      d(13, 750, DateTime(2026, 11, 2), 'Virement compte épargne'),
      d(1, 650, DateTime(2026, 11, 3), 'Boucherie & poissonnerie'),

      // Octobre 2026
      d(3, 3500, DateTime(2026, 10, 2), 'Loyer appartement'),
      d(1, 2100, DateTime(2026, 10, 15), 'Courses du mois'),
      d(2, 1400, DateTime(2026, 10, 5), 'Scolarité'),
      d(4, 510, DateTime(2026, 10, 14), 'Eau, Élec & Gaz'),
      d(5, 950, DateTime(2026, 10, 20), 'Carburant'),
      d(6, 300, DateTime(2026, 10, 22), 'Hammam & Coiffeur'),
      d(7, 650, DateTime(2026, 10, 19), 'Budget Madame'),
      d(8, 350, DateTime(2026, 10, 25), 'Cadeau anniversaire'),
      d(9, 250, DateTime(2026, 10, 4), 'Provision huile/miel'),
      d(10, 450, DateTime(2026, 10, 4), 'Provision Aïd/Voyages'),
      d(11, 300, DateTime(2026, 10, 4), 'Provision Auto'),
      d(12, 250, DateTime(2026, 10, 11), 'Pharmacie'),
      d(13, 800, DateTime(2026, 10, 3), 'Épargne mensuelle'),

      // Septembre 2026
      d(3, 3500, DateTime(2026, 9, 2), 'Loyer appartement'),
      d(2, 2450, DateTime(2026, 9, 4), 'Rentrée scolaire & fournitures'),
      d(1, 2300, DateTime(2026, 9, 18), 'Courses & alimentation'),
      d(4, 540, DateTime(2026, 9, 15), 'Eau, Élec & Gaz'),
      d(5, 1100, DateTime(2026, 9, 21), 'Carburant rentrée'),
      d(6, 280, DateTime(2026, 9, 19), 'Coiffeur'),
      d(7, 750, DateTime(2026, 9, 12), 'Vêtements rentrée'),
      d(8, 400, DateTime(2026, 9, 26), 'Famille'),
      d(11, 650, DateTime(2026, 9, 10), 'Vidange & entretien'),
      d(12, 450, DateTime(2026, 9, 22), 'Consultation médicale'),

      // Août 2026
      d(3, 3500, DateTime(2026, 8, 2), 'Loyer appartement'),
      d(1, 2450, DateTime(2026, 8, 16), 'Courses & sorties été'),
      d(10, 2200, DateTime(2026, 8, 10), 'Séjour Tanger / Agadir'),
      d(5, 1450, DateTime(2026, 8, 14), 'Carburant & autoroute'),
      d(4, 460, DateTime(2026, 8, 15), 'Eau & Élec'),
      d(8, 600, DateTime(2026, 8, 18), 'Cadeaux famille'),
      d(6, 320, DateTime(2026, 8, 20), 'Hammam & soins'),
      d(7, 680, DateTime(2026, 8, 12), 'Budget Madame'),
      d(13, 900, DateTime(2026, 8, 3), 'Épargne'),
    ];
  }
}
