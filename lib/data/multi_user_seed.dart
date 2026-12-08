import '../models/models.dart';
import 'initial_data.dart';

/// Données initiales multi-utilisateurs :
/// 1 Administrateur + 9 utilisateurs marocains réalistes, 1 foyer/couple pré-configuré
/// et des objectifs financiers (voyage, voiture, maison, achats...).
class MultiUserSeed {
  MultiUserSeed._();

  static List<UserAccount> createUsers() {
    return [
      UserAccount(
        id: 'admin',
        nom: 'Admin Masroufi',
        email: 'admin@masroufi.ma',
        motDePasse: 'admin123',
        role: UserRole.ADMIN,
        actif: true,
        avatarColorHex: '#1A2421',
      ),
      UserAccount(
        id: 'u1',
        nom: 'Amine Benali',
        email: 'amine@masroufi.ma',
        motDePasse: '1234',
        avatarColorHex: '#0D6E52',
      ),
      UserAccount(
        id: 'u2',
        nom: 'Salma El Idrissi',
        email: 'salma@masroufi.ma',
        motDePasse: '1234',
        avatarColorHex: '#EC4899',
      ),
      UserAccount(
        id: 'u3',
        nom: 'Youssef Tazi',
        email: 'youssef@masroufi.ma',
        motDePasse: '1234',
        avatarColorHex: '#3B82F6',
        foyerId: 'foyer_1',
      ),
      UserAccount(
        id: 'u4',
        nom: 'Nadia Tazi',
        email: 'nadia@masroufi.ma',
        motDePasse: '1234',
        avatarColorHex: '#8B5CF6',
        foyerId: 'foyer_1',
      ),
      UserAccount(
        id: 'u5',
        nom: 'Karim Mansouri',
        email: 'karim@masroufi.ma',
        motDePasse: '1234',
        avatarColorHex: '#E89B3C',
      ),
      UserAccount(
        id: 'u6',
        nom: 'Leila Chraibi',
        email: 'leila@masroufi.ma',
        motDePasse: '1234',
        avatarColorHex: '#14B8A6',
      ),
      UserAccount(
        id: 'u7',
        nom: 'Omar Berrada',
        email: 'omar@masroufi.ma',
        motDePasse: '1234',
        avatarColorHex: '#6366F1',
      ),
      UserAccount(
        id: 'u8',
        nom: 'Kenza Alaoui',
        email: 'kenza@masroufi.ma',
        motDePasse: '1234',
        avatarColorHex: '#D94E4E',
      ),
      UserAccount(
        id: 'u9',
        nom: 'Hamza Fassi',
        email: 'hamza@masroufi.ma',
        motDePasse: '1234',
        avatarColorHex: '#1F8A6B',
      ),
    ];
  }

  static List<CoupleFoyer> createInitialFoyers() {
    return [
      CoupleFoyer(
        id: 'foyer_1',
        nom: 'Foyer Tazi (Maison)',
        user1Id: 'u3',
        user2Id: 'u4',
        dateCreation: DateTime(2026, 8, 1),
      ),
    ];
  }

  static List<Revenu> createRevenusForUser(UserAccount user) {
    if (user.id == 'u1') {
      return InitialMasroufiData.createRevenus()
          .map((r) => r.copyWith(userId: user.id, auteurNom: 'Amine'))
          .toList();
    }
    if (user.isAdmin) {
      return [
        Revenu(
          id: 901,
          montant: 16000,
          source: 'Salaire Direction',
          type: TypeRevenu.FIXE,
          date: DateTime(2026, 11, 1),
          mois: 11,
          annee: 2026,
          userId: user.id,
          auteurNom: 'Admin',
        ),
      ];
    }

    final baseSalary = _salaryForUser(user.id);
    final bonus = _bonusForUser(user.id);
    final firstName = user.nom.split(' ').first;
    final List<Revenu> list = [];
    int id = 100 + user.id.hashCode.abs() % 500;

    for (final mois in [8, 9, 10, 11]) {
      list.add(
        Revenu(
          id: id++,
          montant: baseSalary,
          source: 'Salaire mensuel',
          type: TypeRevenu.FIXE,
          date: DateTime(2026, mois, 1),
          mois: mois,
          annee: 2026,
          userId: user.id,
          auteurNom: firstName,
        ),
      );
      if (mois == 11 && bonus > 0) {
        list.add(
          Revenu(
            id: id++,
            montant: bonus,
            source: 'Prime mensuelle',
            type: TypeRevenu.PONCTUEL,
            date: DateTime(2026, mois, 12),
            mois: mois,
            annee: 2026,
            userId: user.id,
            auteurNom: firstName,
          ),
        );
      }
    }
    return list;
  }

  static List<Depense> createDepensesForUser(UserAccount user) {
    if (user.id == 'u1') {
      return InitialMasroufiData.createDepenses()
          .map((d) => d.copyWith(userId: user.id, auteurNom: 'Amine'))
          .toList();
    }
    if (user.isAdmin) {
      return [
        Depense(
          id: 9001,
          montant: 4000,
          description: 'Loyer bureau & charges',
          date: DateTime(2026, 11, 3),
          categorieId: 3,
          userId: user.id,
          auteurNom: 'Admin',
        ),
        Depense(
          id: 9002,
          montant: 1850,
          description: 'Courses & restauration',
          date: DateTime(2026, 11, 14),
          categorieId: 1,
          userId: user.id,
          auteurNom: 'Admin',
        ),
      ];
    }

    final firstName = user.nom.split(' ').first;
    final factor = _expenseScaleForUser(user.id);
    int id = 2000 + (user.id.hashCode.abs() % 900);

    Depense d(int catId, double baseAmt, int mois, int day, String desc) =>
        Depense(
          id: id++,
          montant: (baseAmt * factor).roundToDouble(),
          description: desc,
          date: DateTime(2026, mois, day),
          categorieId: catId,
          userId: user.id,
          auteurNom: firstName,
        );

    final List<Depense> items = [];
    for (final mois in [8, 9, 10, 11]) {
      items.addAll([
        d(3, 2200, mois, 2, 'Contribution loyer'),
        d(1, 1500, mois, 15, 'Courses & alimentation'),
        d(4, 340, mois, 16, 'Eau, Élec & Wifi'),
        d(5, 650, mois, 19, 'Transport & carburant'),
        d(13, 850, mois, 5, 'Épargne mensuelle'),
        d(6, 220, mois, 21, 'Soins & coiffeur'),
      ]);
      if (mois == 11) {
        items.add(d(8, 350, mois, 18, 'Cadeau famille'));
      }
    }
    return items;
  }

  static List<ObjectifFinancier> createObjectifsForUser(UserAccount user) {
    final firstName = user.nom.split(' ').first;
    switch (user.id) {
      case 'u1':
        return [
          ObjectifFinancier(
            id: 1,
            titre: 'Voyage à Istanbul',
            type: TypeObjectif.VOYAGE,
            montantCible: 18000,
            montantActuel: 7500,
            dateEcheance: DateTime(2027, 5, 15),
            iconeCode: 'plane',
            couleurHex: '#3B82F6',
            estPartageFoyer: true,
            proprietaireUserId: 'u1',
            contributions: [
              ContributionObjectif(
                id: 1,
                montant: 4500,
                date: DateTime(2026, 9, 10),
                auteurUserId: 'u1',
                auteurNom: firstName,
                note: 'Épargne initiale',
              ),
              ContributionObjectif(
                id: 2,
                montant: 3000,
                date: DateTime(2026, 11, 5),
                auteurUserId: 'u1',
                auteurNom: firstName,
                note: 'Prime novembre',
              ),
            ],
          ),
          ObjectifFinancier(
            id: 2,
            titre: 'Achat Voiture (Dacia Sandero)',
            type: TypeObjectif.VOITURE,
            montantCible: 145000,
            montantActuel: 42000,
            dateEcheance: DateTime(2028, 3, 1),
            iconeCode: 'car',
            couleurHex: '#0D6E52',
            estPartageFoyer: true,
            proprietaireUserId: 'u1',
            contributions: [
              ContributionObjectif(
                id: 3,
                montant: 42000,
                date: DateTime(2026, 10, 1),
                auteurUserId: 'u1',
                auteurNom: firstName,
                note: 'Apport personnel cumulé',
              ),
            ],
          ),
          ObjectifFinancier(
            id: 3,
            titre: 'MacBook Pro Travail',
            type: TypeObjectif.ACHAT,
            montantCible: 16000,
            montantActuel: 9600,
            dateEcheance: DateTime(2027, 2, 1),
            iconeCode: 'laptop',
            couleurHex: '#E89B3C',
            estPartageFoyer: false,
            proprietaireUserId: 'u1',
            contributions: [
              ContributionObjectif(
                id: 4,
                montant: 9600,
                date: DateTime(2026, 10, 20),
                auteurUserId: 'u1',
                auteurNom: firstName,
                note: 'Mission freelance',
              ),
            ],
          ),
        ];
      case 'u2':
        return [
          ObjectifFinancier(
            id: 10,
            titre: 'Séjour Marrakech & Agadir',
            type: TypeObjectif.VOYAGE,
            montantCible: 9000,
            montantActuel: 4200,
            dateEcheance: DateTime(2027, 4, 10),
            iconeCode: 'compass',
            couleurHex: '#EC4899',
            estPartageFoyer: true,
            proprietaireUserId: 'u2',
          ),
          ObjectifFinancier(
            id: 11,
            titre: 'Fonds Projet Personnel',
            type: TypeObjectif.EPARGNE,
            montantCible: 25000,
            montantActuel: 11500,
            dateEcheance: DateTime(2027, 9, 1),
            iconeCode: 'piggy-bank',
            couleurHex: '#0D6E52',
            estPartageFoyer: false,
            proprietaireUserId: 'u2',
          ),
        ];
      case 'u3':
        return [
          ObjectifFinancier(
            id: 20,
            titre: 'Apport Appartement Casablanca',
            type: TypeObjectif.MAISON,
            montantCible: 200000,
            montantActuel: 86000,
            dateEcheance: DateTime(2028, 6, 1),
            iconeCode: 'home',
            couleurHex: '#0D6E52',
            estPartageFoyer: true,
            proprietaireUserId: 'u3',
            contributions: [
              ContributionObjectif(
                id: 21,
                montant: 50000,
                date: DateTime(2026, 9, 1),
                auteurUserId: 'u3',
                auteurNom: 'Youssef',
                note: 'Apport Youssef',
              ),
              ContributionObjectif(
                id: 22,
                montant: 36000,
                date: DateTime(2026, 10, 15),
                auteurUserId: 'u4',
                auteurNom: 'Nadia',
                note: 'Apport Nadia',
              ),
            ],
          ),
        ];
      case 'u4':
        return [
          ObjectifFinancier(
            id: 30,
            titre: 'Voiture Familiale Hybride',
            type: TypeObjectif.VOITURE,
            montantCible: 180000,
            montantActuel: 54000,
            dateEcheance: DateTime(2028, 1, 15),
            iconeCode: 'car',
            couleurHex: '#8B5CF6',
            estPartageFoyer: true,
            proprietaireUserId: 'u4',
          ),
        ];
      default:
        if (user.isAdmin) return [];
        return [
          ObjectifFinancier(
            id: 40 + (user.id.hashCode.abs() % 100),
            titre: 'Voyage d\'été & Détente',
            type: TypeObjectif.VOYAGE,
            montantCible: 14000,
            montantActuel: 5200,
            dateEcheance: DateTime(2027, 7, 15),
            iconeCode: 'plane',
            couleurHex: '#0D6E52',
            estPartageFoyer: false,
            proprietaireUserId: user.id,
          ),
        ];
    }
  }

  static double _salaryForUser(String id) {
    switch (id) {
      case 'u2':
        return 9500;
      case 'u3':
        return 11000;
      case 'u4':
        return 8800;
      case 'u5':
        return 14000;
      case 'u6':
        return 10200;
      case 'u7':
        return 7800;
      case 'u8':
        return 9200;
      case 'u9':
        return 12500;
      default:
        return 10000;
    }
  }

  static double _bonusForUser(String id) {
    switch (id) {
      case 'u2':
        return 600;
      case 'u3':
        return 1200;
      case 'u4':
        return 500;
      case 'u5':
        return 1800;
      case 'u9':
        return 1000;
      default:
        return 0;
    }
  }

  static double _expenseScaleForUser(String id) {
    switch (id) {
      case 'u2':
        return 0.92;
      case 'u3':
        return 1.05;
      case 'u4':
        return 0.85;
      case 'u5':
        return 1.25;
      case 'u6':
        return 0.95;
      case 'u7':
        return 0.78;
      case 'u8':
        return 0.88;
      case 'u9':
        return 1.12;
      default:
        return 1.0;
    }
  }
}
