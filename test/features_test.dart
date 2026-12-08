import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:masroufi/models/models.dart';
import 'package:masroufi/services/ai_financial_coach_service.dart';
import 'package:masroufi/services/budget_service.dart';
import 'package:masroufi/services/stats_export_service.dart';

void main() {
  group('StatsExportService', () {
    late BudgetService service;

    setUp(() {
      service = BudgetService();
    });

    test('buildCsvBytes generates UTF-8 BOM CSV with summary, categories and comparison', () {
      final bytes = StatsExportService.buildCsvBytes(
        service: service,
        activePeriod: const MoisAnnee(11, 2026),
        compareA: const MoisAnnee(11, 2026),
        compareB: const MoisAnnee(10, 2026),
      );

      // UTF-8 BOM check
      expect(bytes.take(3).toList(), [0xEF, 0xBB, 0xBF]);
      final csv = utf8.decode(bytes.sublist(3));
      expect(csv, contains('Revenus Totaux,13500,MAD'));
      expect(csv, contains('Dépenses Totales,12020,MAD'));
      expect(csv, contains('Solde Restant,1480,MAD'));
      expect(csv, contains('Nourriture'));
      expect(csv, contains('Cadeaux famille'));
      expect(csv, contains('Novembre 2026'));
      expect(csv, contains('Octobre 2026'));
    });

    test('buildPdfBytes generates a valid non-empty PDF document', () async {
      final bytes = await StatsExportService.buildPdfBytes(
        service: service,
        activePeriod: const MoisAnnee(11, 2026),
        compareA: const MoisAnnee(11, 2026),
        compareB: const MoisAnnee(10, 2026),
      );

      expect(bytes.length, greaterThan(500));
      final header = ascii.decode(bytes.take(5).toList());
      expect(header, '%PDF-');
    });
  });

  group('AiFinancialCoachService', () {
    late BudgetService service;

    setUp(() {
      service = BudgetService();
    });

    test('buildComparisonPayload includes totals and category breakdown for both months', () {
      final coach = AiFinancialCoachService();
      final payload = coach.buildComparisonPayload(
        service: service,
        monthA: const MoisAnnee(11, 2026),
        monthB: const MoisAnnee(10, 2026),
      );

      final mA = payload['moisA'] as Map<String, dynamic>;
      final mB = payload['moisB'] as Map<String, dynamic>;
      expect(mA['revenus'], 13500);
      expect(mA['depenses'], 12020);
      expect(mA['solde'], 1480);
      expect(mB['revenus'], 12800);
      expect((mA['categories'] as Map<String, dynamic>)['Cadeaux famille'], 650);
      expect((mB['categories'] as Map<String, dynamic>)['Cadeaux famille'], 350);
    });

    test('analyzeComparison falls back to structured French local analysis without API key', () async {
      final coach = AiFinancialCoachService();
      final result = await coach.analyzeComparison(
        service: service,
        monthA: const MoisAnnee(11, 2026),
        monthB: const MoisAnnee(10, 2026),
      );

      expect(result.isFromGemini, isFalse);
      expect(result.headline, isNotEmpty);
      expect(result.compliments, isNotEmpty);
      expect(result.advice, isNotEmpty);
      expect(result.focusCategory, 'Cadeaux famille');
    });

    test('analyzeComparison calls Gemini API and parses structured JSON response', () async {
      late Uri capturedUri;
      late Map<String, dynamic> capturedBody;

      final mockClient = MockClient((request) async {
        capturedUri = request.url;
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {
                      'text': jsonEncode({
                        'headline': 'Très beau mois de novembre avec un solde en hausse !',
                        'compliments': [
                          'Votre solde progresse grâce à la hausse des revenus.',
                          'Les dépenses de Hammam/Coiffeur et Femme ont diminué.',
                        ],
                        'advice': [
                          'Fixez un plafond strict de 500 MAD pour Cadeaux famille.',
                          'Anticipez le carburant Diesel avec un suivi hebdomadaire.',
                        ],
                        'focus_category': 'Cadeaux famille',
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final coach = AiFinancialCoachService(httpClient: mockClient);
      final result = await coach.analyzeComparison(
        service: service,
        monthA: const MoisAnnee(11, 2026),
        monthB: const MoisAnnee(10, 2026),
        apiKeyOverride: 'test-gemini-key',
      );

      expect(capturedUri.host, 'generativelanguage.googleapis.com');
      expect(capturedUri.queryParameters['key'], 'test-gemini-key');
      expect(
        (capturedBody['generationConfig'] as Map<String, dynamic>)['responseMimeType'],
        'application/json',
      );
      expect(result.isFromGemini, isTrue);
      expect(result.headline, contains('solde en hausse'));
      expect(result.compliments.length, 2);
      expect(result.advice.length, 2);
      expect(result.focusCategory, 'Cadeaux famille');
    });

    test('analyzeComparison falls back cleanly when Gemini API fails', () async {
      final mockClient = MockClient(
        (_) async => http.Response('{"error":"quota"}', 500),
      );
      final coach = AiFinancialCoachService(httpClient: mockClient);
      final result = await coach.analyzeComparison(
        service: service,
        monthA: const MoisAnnee(11, 2026),
        monthB: const MoisAnnee(10, 2026),
        apiKeyOverride: 'test-gemini-key',
      );

      expect(result.isFromGemini, isFalse);
      expect(result.fallbackNote, isNotNull);
      expect(result.compliments, isNotEmpty);
      expect(result.advice, isNotEmpty);
    });
  });

  group('Multi-User Auth, Couple Foyer & Objectifs', () {
    late BudgetService service;

    setUp(() {
      service = BudgetService();
    });

    test('Initial seed has 1 admin + 9 standard users and supports login/logout/suspension', () {
      expect(service.utilisateurs.length, 10);
      expect(service.utilisateurs.where((u) => u.isAdmin).length, 1);
      expect(service.utilisateursStandard.length, 9);

      final bad = service.login('amine@masroufi.ma', 'wrong');
      expect(bad.success, isFalse);

      final adminLogin = service.login('admin@masroufi.ma', 'admin123');
      expect(adminLogin.success, isTrue);
      expect(service.currentUser.isAdmin, isTrue);

      service.adminToggleUserActive('u5');
      service.logout();
      final suspendedLogin = service.login('karim@masroufi.ma', '1234');
      expect(suspendedLogin.success, isFalse);
    });

    test('Combining two users into a Couple Foyer merges income, expenses, and shared objectifs', () {
      service.loginAsUser('u1');
      final soloIncome = service.calculerRevenuTotal(11, 2026);
      final soloExpense = service.calculerDepensesTotales(11, 2026);

      final foyer = service.combinerUtilisateursEnCouple(
        'u1',
        'u2',
        nomFoyer: 'Maison Amine & Salma',
      );
      expect(foyer, isNotNull);
      expect(service.isCombinedCoupleView, isTrue);

      final combinedIncome = service.calculerRevenuTotal(11, 2026);
      final combinedExpense = service.calculerDepensesTotales(11, 2026);
      expect(combinedIncome, greaterThan(soloIncome));
      expect(combinedExpense, greaterThan(soloExpense));
      expect(service.getPartnerBreakdown(11, 2026).length, 2);

      // Switching to personal view restores individual figures
      service.setCoupleViewMode(CoupleViewMode.PERSONNEL);
      expect(service.calculerRevenuTotal(11, 2026), soloIncome);
      expect(service.calculerDepensesTotales(11, 2026), soloExpense);

      service.dissocierCouple(foyer!.id);
      expect(service.currentFoyer, isNull);
    });

    test('Objectifs CRUD and contributions update progress and optional savings expense', () {
      service.loginAsUser('u1');
      final initialCount = service.objectifs.length;
      final beforeDepenses = service.calculerDepensesTotales(11, 2026);

      final obj = service.ajouterObjectif(
        titre: 'Voiture Familiale',
        type: TypeObjectif.VOITURE,
        montantCible: 100000,
        montantInitial: 25000,
        dateEcheance: DateTime(2028, 1, 1),
        iconeCode: 'car',
        couleurHex: '#0D6E52',
      );
      expect(service.objectifs.length, initialCount + 1);
      expect(obj.pourcentage, 25);

      service.contribuerObjectif(
        obj.id,
        15000,
        note: 'Épargne annuelle',
        creerDepenseEpargne: true,
      );
      expect(obj.montantActuel, 40000);
      expect(obj.pourcentage, 40);
      expect(obj.contributions.length, 2);
      expect(service.calculerDepensesTotales(11, 2026), beforeDepenses + 15000);

      service.supprimerObjectif(obj.id);
      expect(service.objectifs.length, initialCount);
    });
  });
}
