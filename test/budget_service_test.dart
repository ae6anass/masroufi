import 'package:flutter_test/flutter_test.dart';
import 'package:masroufi/models/models.dart';
import 'package:masroufi/services/budget_service.dart';

void main() {
  group('BudgetService UML Architecture Tests', () {
    late BudgetService service;

    setUp(() {
      service = BudgetService();
    });

    test('calculerRevenuTotal, DepensesTotales, SoldeRestant, TauxEpargne for Nov 2026', () {
      // Nov 2026: fixed 12000 + bonus 1500 = 13500
      expect(service.calculerRevenuTotal(11, 2026), 13500);
      // Sum of Nov 2026 expenses in initial data = 12020
      expect(service.calculerDepensesTotales(11, 2026), 12020);
      expect(service.calculerSoldeRestant(11, 2026), 1480);
      expect(service.calculerTauxEpargne(11, 2026).round(), 11);
    });

    test('verifierAlertes detects DEPASSEMENT_PLAFOND and DEPASSEMENT_REVENU', () {
      // Initial Nov 2026: Cadeaux famille (id 8) spent 650 > limit 500 -> DEPASSEMENT_PLAFOND
      final alertesInitiales = service.verifierAlertes(11, 2026);
      expect(
        alertesInitiales.any((a) => a.type == TypeAlerte.DEPASSEMENT_PLAFOND),
        isTrue,
      );
      expect(
        alertesInitiales.any((a) => a.type == TypeAlerte.DEPASSEMENT_REVENU),
        isFalse,
      );

      // Enable over-budget demo -> triggers DEPASSEMENT_REVENU
      service.setDemoOverBudget(true);
      final alertesDemo = service.verifierAlertes(11, 2026);
      expect(
        alertesDemo.any((a) => a.type == TypeAlerte.DEPASSEMENT_REVENU),
        isTrue,
      );
    });

    test('comparerMois returns valid comparison map', () {
      final cmp = service.comparerMois(11, 10);
      final m1 = cmp['mois1'] as Map<String, dynamic>;
      final m2 = cmp['mois2'] as Map<String, dynamic>;

      expect(m1['revenus'], 13500);
      expect(m2['revenus'], 12800);
      expect(cmp['ecartRevenus'], 700);
    });

    test('CRUD Depense updates calculations', () {
      final before = service.calculerDepensesTotales(11, 2026);
      final created = service.ajouterDepense(
        montant: 500,
        categorieId: 1,
        date: DateTime(2026, 11, 24),
        description: 'Test Marjane',
      );
      expect(service.calculerDepensesTotales(11, 2026), before + 500);

      service.modifierDepense(created.copyWith(montant: 750));
      expect(service.calculerDepensesTotales(11, 2026), before + 750);

      service.supprimerDepense(created.id);
      expect(service.calculerDepensesTotales(11, 2026), before);
    });

    test('CRUD Categorie works for custom categories', () {
      final initialCount = service.categories.length;
      final cat = service.ajouterCategorie(
        nom: 'Sport',
        iconeCode: 'heart',
        couleurHex: '#0D6E52',
        estProvision: false,
        plafondMensuel: 300,
      );
      expect(service.categories.length, initialCount + 1);
      expect(cat.estPredefinie, isFalse);

      service.fixerPlafond(cat.id, 450);
      expect(service.getCategorieById(cat.id).plafondMensuel, 450);

      expect(service.supprimerCategorie(cat.id), isTrue);
      expect(service.categories.length, initialCount);
    });

    test('Adding expense in a new month adds it to moisDisponibles and activates it', () {
      final dec = const MoisAnnee(12, 2026);
      expect(service.moisDisponibles.contains(dec), isFalse);

      service.ajouterDepense(
        montant: 320,
        categorieId: 1,
        date: DateTime(2026, 12, 5),
        description: 'Courses décembre',
      );

      expect(service.moisDisponibles.contains(dec), isTrue);
      expect(service.moisActif, dec);
      expect(service.calculerDepensesTotales(12, 2026), 320);
    });

    test('Editing demo over-budget expense converts it to a real expense', () {
      service.setDemoOverBudget(true);
      final demoExp = service.getDepensesDuMois(11, 2026).firstWhere((d) => d.isDemo);
      service.modifierDepense(demoExp.copyWith(montant: 2000, description: 'Pneus'));

      expect(service.demoOverBudget, isFalse);
      final deps = service.getDepensesDuMois(11, 2026);
      expect(deps.any((d) => d.isDemo), isFalse);
      expect(deps.any((d) => d.description == 'Pneus' && d.montant == 2000), isTrue);
    });
  });
}
