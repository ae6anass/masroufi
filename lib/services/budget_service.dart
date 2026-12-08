import 'dart:math';
import 'package:flutter/foundation.dart';
import '../data/initial_data.dart';
import '../data/multi_user_seed.dart';
import '../models/models.dart';

/// Paire (mois, annee) représentant une période mensuelle.
class MoisAnnee {
  final int mois;
  final int annee;

  const MoisAnnee(this.mois, this.annee);

  String get key => '$annee-${mois.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MoisAnnee && mois == other.mois && annee == other.annee;

  @override
  int get hashCode => Object.hash(mois, annee);
}

/// Résultat d'une tentative d'authentification.
class AuthResult {
  final bool success;
  final UserAccount? user;
  final String? errorMessage;

  const AuthResult._({
    required this.success,
    this.user,
    this.errorMessage,
  });

  factory AuthResult.ok(UserAccount user) =>
      AuthResult._(success: true, user: user);

  factory AuthResult.error(String message) =>
      AuthResult._(success: false, errorMessage: message);
}

/// Répartition financière d'un partenaire au sein d'un foyer.
class PartnerBudgetSummary {
  final UserAccount user;
  final double revenus;
  final double depenses;

  const PartnerBudgetSummary({
    required this.user,
    required this.revenus,
    required this.depenses,
  });

  double get solde => revenus - depenses;
}

class _UserBudgetData {
  List<Categorie> categories;
  List<Revenu> revenus;
  List<Depense> depenses;
  List<ObjectifFinancier> objectifs;
  final Map<String, bool> alertesLues = {};

  _UserBudgetData({
    required this.categories,
    required this.revenus,
    required this.depenses,
    required this.objectifs,
  });
}

/// Service central conforme au diagramme de classes UML (`BudgetService`).
/// Gère les calculs budgétaires, les CRUD (Revenus, Dépenses, Catégories, Objectifs),
/// l'authentification multi-utilisateurs (Admin + utilisateurs), le mode Couple/Foyer,
/// la vérification des alertes et la comparaison entre mois.
class BudgetService extends ChangeNotifier {
  BudgetService() {
    _initData();
  }

  late List<UserAccount> _users;
  late List<CoupleFoyer> _foyers;
  late Map<String, _UserBudgetData> _userData;

  String _currentUserId = 'u1';
  bool _isAuthenticated = false;
  CoupleViewMode _coupleViewMode = CoupleViewMode.FOYER_COMBINE;

  int _nextCategorieId = 100;
  int _nextRevenuId = 1000;
  int _nextDepenseId = 10000;
  int _nextObjectifId = 500;
  int _nextContributionId = 500;
  int _nextUserNum = 10;
  int _nextFoyerNum = 2;

  /// Mois disponibles dans l'historique (ordre chronologique).
  late List<MoisAnnee> _moisDisponibles;
  List<MoisAnnee> get moisDisponibles => List.unmodifiable(_moisDisponibles);

  MoisAnnee _moisActif = const MoisAnnee(11, 2026);
  bool _demoOverBudget = false;

  void _initData() {
    _users = MultiUserSeed.createUsers();
    _foyers = MultiUserSeed.createInitialFoyers();
    _userData = {
      for (final user in _users)
        user.id: _UserBudgetData(
          categories: InitialMasroufiData.createCategories(),
          revenus: MultiUserSeed.createRevenusForUser(user),
          depenses: MultiUserSeed.createDepensesForUser(user),
          objectifs: MultiUserSeed.createObjectifsForUser(user),
        ),
    };
    _currentUserId = 'u1';
    _isAuthenticated = false;
    _coupleViewMode = CoupleViewMode.FOYER_COMBINE;
    _nextCategorieId = 100;
    _nextRevenuId = 1000;
    _nextDepenseId = 10000;
    _nextObjectifId = 500;
    _nextContributionId = 500;
    _nextUserNum = 10;
    _nextFoyerNum = 2;
    _moisDisponibles = [
      const MoisAnnee(8, 2026),
      const MoisAnnee(9, 2026),
      const MoisAnnee(10, 2026),
      const MoisAnnee(11, 2026),
    ];
    _moisActif = const MoisAnnee(11, 2026);
    _demoOverBudget = false;
  }

  // ---------------------------------------------------------------------------
  // Authentification & Comptes (Admin + Utilisateurs)
  // ---------------------------------------------------------------------------

  List<UserAccount> get utilisateurs => List.unmodifiable(_users);

  List<UserAccount> get utilisateursStandard =>
      List.unmodifiable(_users.where((u) => !u.isAdmin));

  UserAccount get currentUser => _users.firstWhere(
        (u) => u.id == _currentUserId,
        orElse: () => _users.first,
      );

  bool get isAuthenticated => _isAuthenticated;

  UserAccount? getUserById(String userId) {
    for (final u in _users) {
      if (u.id == userId) return u;
    }
    return null;
  }

  AuthResult login(String emailOuNom, String motDePasse) {
    final query = emailOuNom.trim().toLowerCase();
    if (query.isEmpty || motDePasse.isEmpty) {
      return AuthResult.error('Veuillez saisir votre identifiant et mot de passe.');
    }

    UserAccount? found;
    for (final u in _users) {
      if (u.email.toLowerCase() == query ||
          u.id.toLowerCase() == query ||
          u.nom.toLowerCase() == query) {
        found = u;
        break;
      }
    }

    if (found == null) {
      return AuthResult.error('Aucun compte trouvé avec cet identifiant.');
    }
    if (!found.actif) {
      return AuthResult.error('Ce compte a été suspendu par l\'administrateur.');
    }
    if (found.motDePasse != motDePasse) {
      return AuthResult.error('Mot de passe incorrect.');
    }

    _currentUserId = found.id;
    _isAuthenticated = true;
    _demoOverBudget = false;
    _coupleViewMode = CoupleViewMode.FOYER_COMBINE;
    notifyListeners();
    return AuthResult.ok(found);
  }

  bool loginAsUser(String userId) {
    final user = getUserById(userId);
    if (user == null || !user.actif) return false;
    _currentUserId = user.id;
    _isAuthenticated = true;
    _demoOverBudget = false;
    _coupleViewMode = CoupleViewMode.FOYER_COMBINE;
    notifyListeners();
    return true;
  }

  UserAccount? registerUser({
    required String nom,
    required String email,
    required String motDePasse,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    if (nom.trim().isEmpty || cleanEmail.isEmpty || motDePasse.isEmpty) {
      return null;
    }
    if (_users.any((u) => u.email.toLowerCase() == cleanEmail)) {
      return null;
    }

    final palette = InitialMasroufiData.chartPaletteHex;
    final newUser = UserAccount(
      id: 'u${_nextUserNum++}',
      nom: nom.trim(),
      email: cleanEmail,
      motDePasse: motDePasse,
      role: UserRole.USER,
      actif: true,
      avatarColorHex: palette[_users.length % palette.length],
    );
    _users.add(newUser);
    _userData[newUser.id] = _UserBudgetData(
      categories: InitialMasroufiData.createCategories(),
      revenus: [],
      depenses: [],
      objectifs: [],
    );
    _currentUserId = newUser.id;
    _isAuthenticated = true;
    _demoOverBudget = false;
    notifyListeners();
    return newUser;
  }

  void logout() {
    _isAuthenticated = false;
    _demoOverBudget = false;
    notifyListeners();
  }

  UserAccount? adminCreateUser({
    required String nom,
    required String email,
    required String motDePasse,
    UserRole role = UserRole.USER,
    double salaireInitial = 9000,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    if (nom.trim().isEmpty || cleanEmail.isEmpty || motDePasse.isEmpty) {
      return null;
    }
    if (_users.any((u) => u.email.toLowerCase() == cleanEmail)) {
      return null;
    }

    final palette = InitialMasroufiData.chartPaletteHex;
    final id = role == UserRole.ADMIN
        ? 'admin_${_nextUserNum++}'
        : 'u${_nextUserNum++}';
    final user = UserAccount(
      id: id,
      nom: nom.trim(),
      email: cleanEmail,
      motDePasse: motDePasse,
      role: role,
      actif: true,
      avatarColorHex: palette[_users.length % palette.length],
    );
    _users.add(user);
    _userData[user.id] = _UserBudgetData(
      categories: InitialMasroufiData.createCategories(),
      revenus: salaireInitial > 0
          ? [
              Revenu(
                id: _nextRevenuId++,
                montant: salaireInitial,
                source: 'Salaire mensuel',
                type: TypeRevenu.FIXE,
                date: DateTime(_moisActif.annee, _moisActif.mois, 1),
                mois: _moisActif.mois,
                annee: _moisActif.annee,
                userId: user.id,
                auteurNom: user.nom.split(' ').first,
              ),
            ]
          : [],
      depenses: [],
      objectifs: [],
    );
    notifyListeners();
    return user;
  }

  void adminToggleUserActive(String userId) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx == -1) return;
    if (_users[idx].id == _currentUserId) return;
    _users[idx].actif = !_users[idx].actif;
    notifyListeners();
  }

  bool adminDeleteUser(String userId) {
    final user = getUserById(userId);
    if (user == null || user.isAdmin || user.id == _currentUserId) {
      return false;
    }
    if (user.foyerId != null) {
      dissocierCouple(user.foyerId!);
    }
    _users.removeWhere((u) => u.id == userId);
    _userData.remove(userId);
    notifyListeners();
    return true;
  }

  void adminResetPassword(String userId, String newPassword) {
    final user = getUserById(userId);
    if (user == null || newPassword.trim().isEmpty) return;
    user.motDePasse = newPassword.trim();
    notifyListeners();
  }

  void adminUpdateUserRole(String userId, UserRole role) {
    final user = getUserById(userId);
    if (user == null || user.id == _currentUserId) return;
    user.role = role;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Couple / Foyer (Combiner deux utilisateurs vivant ensemble)
  // ---------------------------------------------------------------------------

  List<CoupleFoyer> get foyers => List.unmodifiable(_foyers);

  CoupleFoyer? get currentFoyer => getFoyerForUser(_currentUserId);

  UserAccount? get partnerUser => getPartnerForUser(_currentUserId);

  CoupleViewMode get coupleViewMode => _coupleViewMode;

  bool get isCombinedCoupleView =>
      currentFoyer != null && _coupleViewMode == CoupleViewMode.FOYER_COMBINE;

  void setCoupleViewMode(CoupleViewMode mode) {
    if (_coupleViewMode == mode) return;
    _coupleViewMode = mode;
    notifyListeners();
  }

  CoupleFoyer? getFoyerForUser(String userId) {
    final user = getUserById(userId);
    if (user?.foyerId == null) return null;
    for (final f in _foyers) {
      if (f.id == user!.foyerId) return f;
    }
    return null;
  }

  UserAccount? getPartnerForUser(String userId) {
    final foyer = getFoyerForUser(userId);
    if (foyer == null) return null;
    final partnerId = foyer.partnerOf(userId);
    if (partnerId == null) return null;
    return getUserById(partnerId);
  }

  CoupleFoyer? combinerUtilisateursEnCouple(
    String user1Id,
    String user2Id, {
    String? nomFoyer,
  }) {
    if (user1Id == user2Id) return null;
    final u1 = getUserById(user1Id);
    final u2 = getUserById(user2Id);
    if (u1 == null || u2 == null || u1.isAdmin || u2.isAdmin) {
      return null;
    }

    if (u1.foyerId != null) {
      dissocierCouple(u1.foyerId!);
    }
    if (u2.foyerId != null) {
      dissocierCouple(u2.foyerId!);
    }

    final foyerId = 'foyer_${_nextFoyerNum++}';
    final defaultName =
        'Foyer ${u1.nom.split(' ').first} & ${u2.nom.split(' ').first}';
    final foyer = CoupleFoyer(
      id: foyerId,
      nom: (nomFoyer == null || nomFoyer.trim().isEmpty)
          ? defaultName
          : nomFoyer.trim(),
      user1Id: u1.id,
      user2Id: u2.id,
      dateCreation: DateTime.now(),
    );

    _foyers.add(foyer);
    u1.foyerId = foyerId;
    u2.foyerId = foyerId;
    _coupleViewMode = CoupleViewMode.FOYER_COMBINE;
    notifyListeners();
    return foyer;
  }

  CoupleFoyer? rejoindreFoyerParIdentifiant(
    String partnerIdentifier, {
    String? nomFoyer,
  }) {
    final q = partnerIdentifier.trim().toLowerCase();
    if (q.isEmpty) return null;

    // Supporte email, nom, id ou code d'invitation "MAS-U2"
    final normalizedId = q.startsWith('mas-') ? q.substring(4) : q;
    UserAccount? partner;
    for (final u in _users) {
      if (u.id == _currentUserId || u.isAdmin) continue;
      if (u.email.toLowerCase() == q ||
          u.nom.toLowerCase() == q ||
          u.id.toLowerCase() == normalizedId) {
        partner = u;
        break;
      }
    }
    if (partner == null) return null;
    return combinerUtilisateursEnCouple(
      _currentUserId,
      partner.id,
      nomFoyer: nomFoyer,
    );
  }

  void dissocierCouple(String foyerId) {
    final idx = _foyers.indexWhere((f) => f.id == foyerId);
    if (idx == -1) return;
    final foyer = _foyers[idx];
    final u1 = getUserById(foyer.user1Id);
    final u2 = getUserById(foyer.user2Id);
    if (u1 != null && u1.foyerId == foyerId) u1.foyerId = null;
    if (u2 != null && u2.foyerId == foyerId) u2.foyerId = null;
    _foyers.removeAt(idx);
    notifyListeners();
  }

  void renommerFoyer(String foyerId, String nouveauNom) {
    final clean = nouveauNom.trim();
    if (clean.isEmpty) return;
    final idx = _foyers.indexWhere((f) => f.id == foyerId);
    if (idx != -1) {
      _foyers[idx].nom = clean;
      notifyListeners();
    }
  }

  List<PartnerBudgetSummary> getPartnerBreakdown(int mois, int annee) {
    final foyer = currentFoyer;
    if (foyer == null) {
      final me = currentUser;
      final data = _userData[me.id]!;
      return [
        PartnerBudgetSummary(
          user: me,
          revenus: _sumRevenus(data.revenus, mois, annee),
          depenses: _sumDepenses(data.depenses, mois, annee),
        ),
      ];
    }

    final u1 = getUserById(foyer.user1Id);
    final u2 = getUserById(foyer.user2Id);
    final result = <PartnerBudgetSummary>[];
    for (final u in [u1, u2]) {
      if (u == null) continue;
      final data = _userData[u.id]!;
      result.add(
        PartnerBudgetSummary(
          user: u,
          revenus: _sumRevenus(data.revenus, mois, annee),
          depenses: _sumDepenses(data.depenses, mois, annee),
        ),
      );
    }
    return result;
  }

  double _sumRevenus(List<Revenu> list, int mois, int annee) => list
      .where((r) => r.mois == mois && r.annee == annee)
      .fold<double>(0, (sum, r) => sum + r.montant);

  double _sumDepenses(List<Depense> list, int mois, int annee) => list
      .where((d) => d.date.month == mois && d.date.year == annee)
      .fold<double>(0, (sum, d) => sum + d.montant);

  // ---------------------------------------------------------------------------
  // Accès unifié aux données actives (Perso ou Foyer combiné)
  // ---------------------------------------------------------------------------

  _UserBudgetData get _ownData => _userData[_currentUserId]!;

  ({List<Categorie> categories, Map<int, int> partnerCatMap})
      _buildActiveCategories() {
    final ownCats = _ownData.categories;
    final partner = isCombinedCoupleView ? partnerUser : null;
    if (partner == null) {
      return (categories: ownCats, partnerCatMap: const {});
    }

    final partnerCats = _userData[partner.id]!.categories;
    final merged = ownCats.map((c) => c.copyWith()).toList();
    final byNormalizedName = <String, int>{
      for (int i = 0; i < merged.length; i++)
        merged[i].nom.trim().toLowerCase(): i,
    };
    final partnerMap = <int, int>{};

    for (final pCat in partnerCats) {
      final key = pCat.nom.trim().toLowerCase();
      final matchIdx = byNormalizedName[key];
      if (matchIdx != null) {
        final existing = merged[matchIdx];
        final combinedLimit =
            (existing.plafondMensuel ?? 0) + (pCat.plafondMensuel ?? 0);
        merged[matchIdx] = existing.copyWith(
          plafondMensuel: combinedLimit > 0 ? combinedLimit : null,
          alerteActivee: existing.alerteActivee || pCat.alerteActivee,
        );
        partnerMap[pCat.id] = existing.id;
      } else {
        merged.add(pCat.copyWith());
        partnerMap[pCat.id] = pCat.id;
      }
    }

    return (categories: merged, partnerCatMap: partnerMap);
  }

  List<Categorie> get categories =>
      List.unmodifiable(_buildActiveCategories().categories);

  List<Revenu> get revenus {
    final partner = isCombinedCoupleView ? partnerUser : null;
    if (partner == null) return List.unmodifiable(_ownData.revenus);
    return List.unmodifiable([
      ..._ownData.revenus,
      ..._userData[partner.id]!.revenus,
    ]);
  }

  List<Depense> get depenses {
    final active = _buildActiveCategories();
    final partner = isCombinedCoupleView ? partnerUser : null;
    if (partner == null) return List.unmodifiable(_ownData.depenses);

    final mappedPartnerDeps = _userData[partner.id]!.depenses.map((d) {
      final mappedCatId = active.partnerCatMap[d.categorieId] ?? d.categorieId;
      return mappedCatId == d.categorieId
          ? d
          : d.copyWith(categorieId: mappedCatId);
    });
    return List.unmodifiable([..._ownData.depenses, ...mappedPartnerDeps]);
  }

  MoisAnnee get moisActif => _moisActif;
  bool get demoOverBudget => _demoOverBudget;

  void setMoisActif(MoisAnnee period) {
    final added = _ajouterMoisSiAbsent(period);
    if (_moisActif == period && !added) return;
    _moisActif = period;
    notifyListeners();
  }

  void precedentMois() {
    final idx = _moisDisponibles.indexOf(_moisActif);
    if (idx > 0) {
      _moisActif = _moisDisponibles[idx - 1];
      notifyListeners();
    }
  }

  void suivantMois() {
    final idx = _moisDisponibles.indexOf(_moisActif);
    if (idx >= 0 && idx < _moisDisponibles.length - 1) {
      _moisActif = _moisDisponibles[idx + 1];
      notifyListeners();
    }
  }

  void setDemoOverBudget(bool enabled) {
    if (_demoOverBudget == enabled) return;
    _demoOverBudget = enabled;
    notifyListeners();
  }

  void resetDemoData() {
    final currentId = _currentUserId;
    final wasAuth = _isAuthenticated;
    _initData();
    if (_userData.containsKey(currentId)) {
      _currentUserId = currentId;
    }
    _isAuthenticated = wasAuth;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Méthodes UML exactes de BudgetService
  // ---------------------------------------------------------------------------

  /// +calculerRevenuTotal(mois, annee) : double
  double calculerRevenuTotal(int mois, int annee) {
    return revenus
        .where((r) => r.mois == mois && r.annee == annee)
        .fold<double>(0, (sum, r) => sum + r.montant);
  }

  double calculerRevenuFixe(int mois, int annee) {
    return revenus
        .where((r) =>
            r.mois == mois && r.annee == annee && r.type == TypeRevenu.FIXE)
        .fold<double>(0, (sum, r) => sum + r.montant);
  }

  double calculerRevenuPonctuel(int mois, int annee) {
    return revenus
        .where((r) =>
            r.mois == mois && r.annee == annee && r.type == TypeRevenu.PONCTUEL)
        .fold<double>(0, (sum, r) => sum + r.montant);
  }

  /// +calculerDepensesTotales(mois, annee) : double
  double calculerDepensesTotales(int mois, int annee) {
    return getDepensesDuMois(mois, annee)
        .fold<double>(0, (sum, d) => sum + d.montant);
  }

  /// +calculerSoldeRestant(mois, annee) : double
  double calculerSoldeRestant(int mois, int annee) {
    return calculerRevenuTotal(mois, annee) -
        calculerDepensesTotales(mois, annee);
  }

  /// +calculerTauxEpargne(mois, annee) : double
  double calculerTauxEpargne(int mois, int annee) {
    final revenu = calculerRevenuTotal(mois, annee);
    if (revenu <= 0) return 0;
    final solde = calculerSoldeRestant(mois, annee);
    return max(0, (solde / revenu) * 100);
  }

  /// `+verifierAlertes(mois, annee) : List<Alerte>`
  List<Alerte> verifierAlertes(int mois, int annee) {
    final List<Alerte> alertes = [];
    final revenuTotal = calculerRevenuTotal(mois, annee);
    final depensesTotales = calculerDepensesTotales(mois, annee);
    final now = DateTime(annee, mois, 24);
    final lues = _ownData.alertesLues;

    if (depensesTotales > revenuTotal) {
      final key = 'rev-$annee-$mois';
      alertes.add(
        Alerte(
          id: key.hashCode,
          type: TypeAlerte.DEPASSEMENT_REVENU,
          message: 'Alerte : Vos dépenses dépassent votre revenu mensuel',
          dateCreation: now,
          estLue: lues[key] ?? false,
        ),
      );
    }

    final parCat = getDepensesParCategorie(mois, annee);
    for (final cat in categories) {
      final plafond = cat.plafondMensuel;
      if (cat.alerteActivee && plafond != null && plafond > 0) {
        final depenseCat = parCat[cat.id] ?? 0;
        if (depenseCat > plafond) {
          final key = 'cat-$annee-$mois-${cat.id}';
          final depassement = (depenseCat - plafond).round();
          alertes.add(
            Alerte(
              id: key.hashCode,
              type: TypeAlerte.DEPASSEMENT_PLAFOND,
              message:
                  'Plafond dépassé pour ${cat.nom} (+$depassement MAD)',
              dateCreation: now,
              estLue: lues[key] ?? false,
            ),
          );
        }
      }
    }

    return alertes;
  }

  void marquerAlerteLue(Alerte alerte, int mois, int annee) {
    final lues = _ownData.alertesLues;
    final revKey = 'rev-$annee-$mois';
    if (revKey.hashCode == alerte.id) {
      lues[revKey] = true;
    } else {
      for (final cat in categories) {
        final catKey = 'cat-$annee-$mois-${cat.id}';
        if (catKey.hashCode == alerte.id) {
          lues[catKey] = true;
          break;
        }
      }
    }
    notifyListeners();
  }

  /// +comparerMois(mois1, mois2) : Map
  Map<String, dynamic> comparerMois(
    int mois1,
    int mois2, {
    int annee1 = 2026,
    int annee2 = 2026,
  }) {
    final rev1 = calculerRevenuTotal(mois1, annee1);
    final dep1 = calculerDepensesTotales(mois1, annee1);
    final solde1 = rev1 - dep1;
    final taux1 = calculerTauxEpargne(mois1, annee1);

    final rev2 = calculerRevenuTotal(mois2, annee2);
    final dep2 = calculerDepensesTotales(mois2, annee2);
    final solde2 = rev2 - dep2;
    final taux2 = calculerTauxEpargne(mois2, annee2);

    return {
      'mois1': {
        'mois': mois1,
        'annee': annee1,
        'revenus': rev1,
        'depenses': dep1,
        'solde': solde1,
        'tauxEpargne': taux1,
      },
      'mois2': {
        'mois': mois2,
        'annee': annee2,
        'revenus': rev2,
        'depenses': dep2,
        'solde': solde2,
        'tauxEpargne': taux2,
      },
      'ecartDepenses': dep1 - dep2,
      'ecartRevenus': rev1 - rev2,
      'ecartSolde': solde1 - solde2,
    };
  }

  // ---------------------------------------------------------------------------
  // Sélecteurs & Utilitaires
  // ---------------------------------------------------------------------------

  Categorie getCategorieById(int id) {
    final activeCats = categories;
    return activeCats.firstWhere(
      (c) => c.id == id,
      orElse: () => Categorie(
        id: -1,
        nom: 'Autre',
        iconeCode: 'shopping-bag',
        couleurHex: '#64726D',
        estProvision: false,
        estPredefinie: false,
        plafondMensuel: 500,
        alerteActivee: false,
      ),
    );
  }

  List<Depense> getDepensesDuMois(int mois, int annee) {
    final activeCats = categories;
    final list = depenses
        .where((d) => d.date.month == mois && d.date.year == annee)
        .toList();

    if (_demoOverBudget &&
        mois == _moisActif.mois &&
        annee == _moisActif.annee) {
      final baseTotal = list.fold<double>(0, (sum, e) => sum + e.montant);
      final totalIncome = calculerRevenuTotal(mois, annee);
      final needed = max<double>(2500, totalIncome - baseTotal + 1150);
      final autoCat = activeCats.firstWhere(
        (c) => c.id == 11,
        orElse: () => activeCats.first,
      );
      list.insert(
        0,
        Depense(
          id: -999,
          montant: needed,
          description: 'Réparation mécanique urgente (Démo)',
          date: DateTime(annee, mois, 24),
          categorieId: autoCat.id,
          isDemo: true,
          userId: _currentUserId,
          auteurNom: currentUser.nom.split(' ').first,
        ),
      );
    }

    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<Revenu> getRevenusDuMois(int mois, int annee) {
    final list =
        revenus.where((r) => r.mois == mois && r.annee == annee).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Map<int, double> getDepensesParCategorie(int mois, int annee) {
    final map = <int, double>{
      for (final c in categories) c.id: 0,
    };
    for (final exp in getDepensesDuMois(mois, annee)) {
      map[exp.categorieId] = (map[exp.categorieId] ?? 0) + exp.montant;
    }
    return map;
  }

  // ---------------------------------------------------------------------------
  // CRUD Dépenses
  // ---------------------------------------------------------------------------

  Depense ajouterDepense({
    required double montant,
    required int categorieId,
    required DateTime date,
    String? description,
  }) {
    final dep = Depense(
      id: _nextDepenseId++,
      montant: montant,
      description: (description?.trim().isEmpty ?? true)
          ? getCategorieById(categorieId).nom
          : description!.trim(),
      date: date,
      categorieId: categorieId,
      userId: _currentUserId,
      auteurNom: currentUser.nom.split(' ').first,
    );
    _ownData.depenses.insert(0, dep);
    _assurerMoisDisponible(date.month, date.year);
    notifyListeners();
    return dep;
  }

  void modifierDepense(Depense updated) {
    if (updated.id == -999) {
      _demoOverBudget = false;
      final realDep = updated.copyWith(
        id: _nextDepenseId++,
        isDemo: false,
        userId: _currentUserId,
        auteurNom: currentUser.nom.split(' ').first,
      );
      _ownData.depenses.insert(0, realDep);
      _assurerMoisDisponible(realDep.date.month, realDep.date.year);
      notifyListeners();
      return;
    }

    for (final data in _userData.values) {
      final idx = data.depenses.indexWhere((d) => d.id == updated.id);
      if (idx != -1) {
        data.depenses[idx] = updated;
        _assurerMoisDisponible(updated.date.month, updated.date.year);
        notifyListeners();
        return;
      }
    }
  }

  void supprimerDepense(int id) {
    if (id == -999) {
      _demoOverBudget = false;
      notifyListeners();
      return;
    }
    for (final data in _userData.values) {
      final before = data.depenses.length;
      data.depenses.removeWhere((d) => d.id == id);
      if (data.depenses.length != before) {
        notifyListeners();
        return;
      }
    }
  }

  // ---------------------------------------------------------------------------
  // CRUD Revenus
  // ---------------------------------------------------------------------------

  Revenu ajouterRevenu({
    required double montant,
    required String source,
    required TypeRevenu type,
    required DateTime date,
  }) {
    final rev = Revenu(
      id: _nextRevenuId++,
      montant: montant,
      source: source.trim().isEmpty
          ? (type == TypeRevenu.FIXE ? 'Salaire' : 'Prime')
          : source.trim(),
      type: type,
      date: date,
      mois: date.month,
      annee: date.year,
      userId: _currentUserId,
      auteurNom: currentUser.nom.split(' ').first,
    );
    _ownData.revenus.add(rev);
    _assurerMoisDisponible(date.month, date.year);
    notifyListeners();
    return rev;
  }

  void supprimerRevenu(int id) {
    for (final data in _userData.values) {
      final before = data.revenus.length;
      data.revenus.removeWhere((r) => r.id == id);
      if (data.revenus.length != before) {
        notifyListeners();
        return;
      }
    }
  }

  void mettreAJourRevenusMensuels(
    int mois,
    int annee,
    double nouveauFixe,
    double nouvellesPrimes,
  ) {
    final firstName = currentUser.nom.split(' ').first;
    _ownData.revenus.removeWhere((r) => r.mois == mois && r.annee == annee);
    if (nouveauFixe > 0) {
      _ownData.revenus.add(
        Revenu(
          id: _nextRevenuId++,
          montant: nouveauFixe,
          source: 'Salaire mensuel',
          type: TypeRevenu.FIXE,
          date: DateTime(annee, mois, 1),
          mois: mois,
          annee: annee,
          userId: _currentUserId,
          auteurNom: firstName,
        ),
      );
    }
    if (nouvellesPrimes > 0) {
      _ownData.revenus.add(
        Revenu(
          id: _nextRevenuId++,
          montant: nouvellesPrimes,
          source: 'Primes & ponctuels',
          type: TypeRevenu.PONCTUEL,
          date: DateTime(annee, mois, 15),
          mois: mois,
          annee: annee,
          userId: _currentUserId,
          auteurNom: firstName,
        ),
      );
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // CRUD Catégories & Plafonds
  // ---------------------------------------------------------------------------

  Categorie ajouterCategorie({
    required String nom,
    required String iconeCode,
    required String couleurHex,
    required bool estProvision,
    required double plafondMensuel,
  }) {
    final cat = Categorie(
      id: _nextCategorieId++,
      nom: nom.trim(),
      iconeCode: iconeCode,
      couleurHex: couleurHex,
      estProvision: estProvision,
      estPredefinie: false,
      plafondMensuel: plafondMensuel,
      alerteActivee: true,
    );
    _ownData.categories.add(cat);
    notifyListeners();
    return cat;
  }

  void modifierCategorie(Categorie updated) {
    final idx = _ownData.categories.indexWhere((c) => c.id == updated.id);
    if (idx != -1) {
      _ownData.categories[idx] = updated;
      notifyListeners();
    }
  }

  bool supprimerCategorie(int id) {
    if (_ownData.categories.length <= 1) return false;
    final before = _ownData.categories.length;
    _ownData.categories.removeWhere((c) => c.id == id);
    if (_ownData.categories.length == before) return false;
    notifyListeners();
    return true;
  }

  void fixerPlafond(int categorieId, double? plafond) {
    final idx = _ownData.categories.indexWhere((c) => c.id == categorieId);
    if (idx != -1) {
      _ownData.categories[idx].plafondMensuel = plafond;
      notifyListeners();
    }
  }

  void basculerAlerteCategorie(int categorieId) {
    final idx = _ownData.categories.indexWhere((c) => c.id == categorieId);
    if (idx != -1) {
      _ownData.categories[idx].alerteActivee =
          !_ownData.categories[idx].alerteActivee;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // CRUD Objectifs (Voyage, Voiture, Maison, Achats...)
  // ---------------------------------------------------------------------------

  List<ObjectifFinancier> get objectifs {
    final own = _ownData.objectifs;
    final partner = isCombinedCoupleView ? partnerUser : null;
    if (partner == null) {
      return List.unmodifiable(own);
    }
    final sharedPartner = _userData[partner.id]!
        .objectifs
        .where((o) => o.estPartageFoyer);
    return List.unmodifiable([...own, ...sharedPartner]);
  }

  double get totalEpargneObjectifs =>
      objectifs.fold<double>(0, (sum, o) => sum + o.montantActuel);

  double get totalCibleObjectifs =>
      objectifs.fold<double>(0, (sum, o) => sum + o.montantCible);

  ObjectifFinancier ajouterObjectif({
    required String titre,
    required TypeObjectif type,
    required double montantCible,
    double montantInitial = 0,
    required DateTime dateEcheance,
    required String iconeCode,
    required String couleurHex,
    bool estPartageFoyer = false,
  }) {
    final firstName = currentUser.nom.split(' ').first;
    final contributions = <ContributionObjectif>[];
    if (montantInitial > 0) {
      contributions.add(
        ContributionObjectif(
          id: _nextContributionId++,
          montant: montantInitial,
          date: DateTime.now(),
          auteurUserId: _currentUserId,
          auteurNom: firstName,
          note: 'Apport initial',
        ),
      );
    }
    final obj = ObjectifFinancier(
      id: _nextObjectifId++,
      titre: titre.trim(),
      type: type,
      montantCible: montantCible,
      montantActuel: montantInitial,
      dateEcheance: dateEcheance,
      iconeCode: iconeCode,
      couleurHex: couleurHex,
      estPartageFoyer: estPartageFoyer && currentFoyer != null,
      proprietaireUserId: _currentUserId,
      contributions: contributions,
    );
    _ownData.objectifs.insert(0, obj);
    notifyListeners();
    return obj;
  }

  void modifierObjectif(ObjectifFinancier updated) {
    for (final data in _userData.values) {
      final idx = data.objectifs.indexWhere((o) => o.id == updated.id);
      if (idx != -1) {
        data.objectifs[idx] = updated;
        notifyListeners();
        return;
      }
    }
  }

  void supprimerObjectif(int objectifId) {
    for (final data in _userData.values) {
      final before = data.objectifs.length;
      data.objectifs.removeWhere((o) => o.id == objectifId);
      if (data.objectifs.length != before) {
        notifyListeners();
        return;
      }
    }
  }

  bool contribuerObjectif(
    int objectifId,
    double montant, {
    String? note,
    bool creerDepenseEpargne = false,
  }) {
    if (montant <= 0) return false;
    ObjectifFinancier? target;
    for (final data in _userData.values) {
      for (final o in data.objectifs) {
        if (o.id == objectifId) {
          target = o;
          break;
        }
      }
      if (target != null) break;
    }
    if (target == null) return false;

    final firstName = currentUser.nom.split(' ').first;
    target.montantActuel += montant;
    target.contributions.insert(
      0,
      ContributionObjectif(
        id: _nextContributionId++,
        montant: montant,
        date: DateTime(_moisActif.annee, _moisActif.mois, 24),
        auteurUserId: _currentUserId,
        auteurNom: firstName,
        note: (note?.trim().isEmpty ?? true) ? 'Versement objectif' : note!.trim(),
      ),
    );

    if (creerDepenseEpargne) {
      final epargneCat = _ownData.categories.firstWhere(
        (c) => c.nom.toLowerCase().contains('épargne'),
        orElse: () => _ownData.categories.last,
      );
      _ownData.depenses.insert(
        0,
        Depense(
          id: _nextDepenseId++,
          montant: montant,
          description: 'Objectif : ${target.titre}',
          date: DateTime(_moisActif.annee, _moisActif.mois, 24),
          categorieId: epargneCat.id,
          userId: _currentUserId,
          auteurNom: firstName,
        ),
      );
    }

    notifyListeners();
    return true;
  }

  Map<String, dynamic> getUserStatsSummary(String userId) {
    final data = _userData[userId];
    if (data == null) {
      return {'revenus': 0.0, 'depenses': 0.0, 'objectifs': 0};
    }
    return {
      'revenus': _sumRevenus(data.revenus, _moisActif.mois, _moisActif.annee),
      'depenses': _sumDepenses(data.depenses, _moisActif.mois, _moisActif.annee),
      'objectifs': data.objectifs.length,
    };
  }

  bool _ajouterMoisSiAbsent(MoisAnnee target) {
    if (_moisDisponibles.contains(target)) return false;
    _moisDisponibles.add(target);
    _moisDisponibles.sort(
      (a, b) => a.annee != b.annee
          ? a.annee.compareTo(b.annee)
          : a.mois.compareTo(b.mois),
    );
    return true;
  }

  void _assurerMoisDisponible(int mois, int annee) {
    final target = MoisAnnee(mois, annee);
    _ajouterMoisSiAbsent(target);
    _moisActif = target;
  }
}
