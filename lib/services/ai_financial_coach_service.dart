import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/formatters.dart';
import 'budget_service.dart';

/// Réponse structurée du Coach Financier IA.
class FinancialCoachAnalysis {
  final String headline;
  final List<String> compliments;
  final List<String> advice;
  final String focusCategory;
  final bool isFromGemini;
  final String? fallbackNote;

  const FinancialCoachAnalysis({
    required this.headline,
    required this.compliments,
    required this.advice,
    required this.focusCategory,
    this.isFromGemini = false,
    this.fallbackNote,
  });

  factory FinancialCoachAnalysis.fromJson(
    Map<String, dynamic> json, {
    bool isFromGemini = false,
    String? fallbackNote,
  }) {
    final rawCompliments = (json['compliments'] as List<dynamic>? ?? const [])
        .map((e) => e.toString().trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final rawAdvice = (json['advice'] as List<dynamic>? ?? const [])
        .map((e) => e.toString().trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final headline = (json['headline'] ?? '').toString().trim();
    final focusCategory = (json['focus_category'] ?? '').toString().trim();

    if (headline.isEmpty || rawCompliments.isEmpty || rawAdvice.isEmpty) {
      throw const FormatException('Réponse JSON du coach incomplète.');
    }

    return FinancialCoachAnalysis(
      headline: headline,
      compliments: rawCompliments,
      advice: rawAdvice,
      focusCategory: focusCategory.isEmpty ? 'Budget général' : focusCategory,
      isFromGemini: isFromGemini,
      fallbackNote: fallbackNote,
    );
  }

  Map<String, dynamic> toJson() => {
        'headline': headline,
        'compliments': compliments,
        'advice': advice,
        'focus_category': focusCategory,
      };
}

/// Service d'analyse financière mensuelle (Gemini API + moteur local intelligent).
class AiFinancialCoachService {
  AiFinancialCoachService({this.httpClient});

  final http.Client? httpClient;

  static const String compileTimeApiKey =
      String.fromEnvironment('GEMINI_API_KEY');

  static const String geminiModel = 'gemini-2.5-flash';

  static const String systemPrompt = '''
Tu es le coach financier personnel de l'application marocaine Masroufi (devise : MAD).
Tu reçois un JSON structuré comparant deux mois : Mois A (le mois analysé) et Mois B (le mois de référence/précédent), avec les totaux Revenus, Dépenses, Solde, Taux d'épargne et la répartition détaillée par catégorie.

Règles strictes de comportement :
1. Langue et ton : Réponds uniquement en français clair, naturel, chaleureux et motivant, cohérent avec l'interface de l'application. Agis comme un coach financier bienveillant et perspicace.
2. Points forts et réussites d'abord : Mets en avant les victoires concrètes de Mois A par rapport à Mois B (ex. : Solde en hausse, Épargne maintenue ou en progression, baisse de certaines dépenses discrétionnaires, respect des plafonds) et félicite sincèrement l'utilisateur.
3. Conseils concrets : Identifie les 2 à 3 catégories où les dépenses ont le plus augmenté ou pesé sur le budget, et donne des astuces réalistes et applicables pour le mois suivant.
4. Format de sortie : Retourne EXCLUSIVEMENT un objet JSON valide respectant exactement cette structure :
{
  "headline": "Courte phrase de synthèse encourageante",
  "compliments": ["Réussite 1", "Réussite 2"],
  "advice": ["Conseil concret 1", "Conseil concret 2"],
  "focus_category": "Nom exact de la catégorie à surveiller le mois prochain"
}
''';

  /// Construit le JSON structuré de comparaison entre Mois A et Mois B.
  Map<String, dynamic> buildComparisonPayload({
    required BudgetService service,
    required MoisAnnee monthA,
    required MoisAnnee monthB,
  }) {
    final cmp = service.comparerMois(
      monthA.mois,
      monthB.mois,
      annee1: monthA.annee,
      annee2: monthB.annee,
    );
    final mA = cmp['mois1'] as Map<String, dynamic>;
    final mB = cmp['mois2'] as Map<String, dynamic>;

    final spendingA = service.getDepensesParCategorie(monthA.mois, monthA.annee);
    final spendingB = service.getDepensesParCategorie(monthB.mois, monthB.annee);

    final categoriesMapA = <String, double>{};
    final categoriesMapB = <String, double>{};
    final categoriesDiff = <Map<String, dynamic>>[];

    for (final cat in service.categories) {
      final valA = spendingA[cat.id] ?? 0;
      final valB = spendingB[cat.id] ?? 0;
      categoriesMapA[cat.nom] = valA;
      categoriesMapB[cat.nom] = valB;
      categoriesDiff.add({
        'categorie': cat.nom,
        'estProvision': cat.estProvision,
        'plafondMensuel': cat.plafondMensuel,
        'montantA': valA,
        'montantB': valB,
        'ecart': valA - valB,
      });
    }

    return {
      'devise': 'MAD',
      'moisA': {
        'label': MasroufiFormatters.formatMonthYear(monthA.mois, monthA.annee),
        'mois': monthA.mois,
        'annee': monthA.annee,
        'revenus': (mA['revenus'] as num).toDouble(),
        'depenses': (mA['depenses'] as num).toDouble(),
        'solde': (mA['solde'] as num).toDouble(),
        'tauxEpargne': (mA['tauxEpargne'] as num).toDouble(),
        'categories': categoriesMapA,
      },
      'moisB': {
        'label': MasroufiFormatters.formatMonthYear(monthB.mois, monthB.annee),
        'mois': monthB.mois,
        'annee': monthB.annee,
        'revenus': (mB['revenus'] as num).toDouble(),
        'depenses': (mB['depenses'] as num).toDouble(),
        'solde': (mB['solde'] as num).toDouble(),
        'tauxEpargne': (mB['tauxEpargne'] as num).toDouble(),
        'categories': categoriesMapB,
      },
      'ecarts': {
        'revenus': (cmp['ecartRevenus'] as num).toDouble(),
        'depenses': (cmp['ecartDepenses'] as num).toDouble(),
        'solde': (cmp['ecartSolde'] as num).toDouble(),
        'parCategorie': categoriesDiff,
      },
    };
  }

  /// Analyse la comparaison via l'API Gemini si une clé API est fournie,
  /// sinon (ou en cas d'erreur réseau/API) via le moteur local structuré.
  Future<FinancialCoachAnalysis> analyzeComparison({
    required BudgetService service,
    required MoisAnnee monthA,
    required MoisAnnee monthB,
    String? apiKeyOverride,
  }) async {
    final payload = buildComparisonPayload(
      service: service,
      monthA: monthA,
      monthB: monthB,
    );

    final effectiveKey = (apiKeyOverride?.trim().isNotEmpty ?? false)
        ? apiKeyOverride!.trim()
        : compileTimeApiKey.trim();

    if (effectiveKey.isEmpty) {
      return analyzeLocally(payload: payload, service: service);
    }

    try {
      return await _callGeminiApi(
        apiKey: effectiveKey,
        payload: payload,
      );
    } catch (_) {
      return analyzeLocally(
        payload: payload,
        service: service,
        fallbackNote:
            'Connexion Gemini indisponible : analyse générée localement à partir de vos données.',
      );
    }
  }

  Future<FinancialCoachAnalysis> _callGeminiApi({
    required String apiKey,
    required Map<String, dynamic> payload,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$geminiModel:generateContent?key=${Uri.encodeQueryComponent(apiKey)}',
    );

    final requestBody = {
      'systemInstruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {
              'text':
                  'Analyse ces données budgétaires mensuelles (Mois A vs Mois B) et renvoie le JSON demandé :\n${jsonEncode(payload)}',
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.4,
        'responseMimeType': 'application/json',
        'responseSchema': {
          'type': 'OBJECT',
          'properties': {
            'headline': {'type': 'STRING'},
            'compliments': {
              'type': 'ARRAY',
              'items': {'type': 'STRING'},
            },
            'advice': {
              'type': 'ARRAY',
              'items': {'type': 'STRING'},
            },
            'focus_category': {'type': 'STRING'},
          },
          'required': [
            'headline',
            'compliments',
            'advice',
            'focus_category',
          ],
        },
      },
    };

    final client = httpClient ?? http.Client();
    final shouldClose = httpClient == null;
    try {
      final response = await client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Gemini HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = decoded['candidates'] as List<dynamic>? ?? const [];
      if (candidates.isEmpty) {
        throw const FormatException('Aucun candidat retourné par Gemini.');
      }
      final first = candidates.first as Map<String, dynamic>;
      final content = first['content'] as Map<String, dynamic>? ?? const {};
      final parts = content['parts'] as List<dynamic>? ?? const [];
      if (parts.isEmpty) {
        throw const FormatException('Réponse Gemini vide.');
      }
      final rawText = (parts.first as Map<String, dynamic>)['text'] as String? ?? '';
      final cleaned = _stripJsonFences(rawText);
      final parsedJson = jsonDecode(cleaned) as Map<String, dynamic>;
      return FinancialCoachAnalysis.fromJson(parsedJson, isFromGemini: true);
    } finally {
      if (shouldClose) {
        client.close();
      }
    }
  }

  /// Moteur d'analyse local intelligent produisant la même structure JSON exacte.
  FinancialCoachAnalysis analyzeLocally({
    required Map<String, dynamic> payload,
    required BudgetService service,
    String? fallbackNote,
  }) {
    final mA = payload['moisA'] as Map<String, dynamic>;
    final mB = payload['moisB'] as Map<String, dynamic>;
    final ecarts = payload['ecarts'] as Map<String, dynamic>;

    final labelA = mA['label'] as String;
    final labelB = mB['label'] as String;
    final revA = (mA['revenus'] as num).toDouble();
    final depA = (mA['depenses'] as num).toDouble();
    final soldeA = (mA['solde'] as num).toDouble();
    final tauxA = (mA['tauxEpargne'] as num).toDouble();

    final ecartSolde = (ecarts['solde'] as num).toDouble();
    final ecartDepenses = (ecarts['depenses'] as num).toDouble();
    final ecartRevenus = (ecarts['revenus'] as num).toDouble();

    final catDiffs = (ecarts['parCategorie'] as List<dynamic>)
        .cast<Map<String, dynamic>>();

    // 1. Phrase d'accroche
    final String headline;
    if (soldeA >= 0 && ecartSolde > 0) {
      headline =
          'Bravo ! Votre solde progresse de ${MasroufiFormatters.formatMAD(ecartSolde, withSign: true)} en $labelA par rapport à $labelB.';
    } else if (soldeA >= 0 && ecartDepenses <= 0) {
      headline =
          'Belle maîtrise en $labelA : vos dépenses reculent et vous gardez un solde positif de ${MasroufiFormatters.formatMAD(soldeA)}.';
    } else if (soldeA >= 0) {
      headline =
          'Vous restez dans le vert en $labelA avec ${MasroufiFormatters.formatMAD(soldeA)} d\'économie, malgré quelques postes en hausse.';
    } else {
      headline =
          'Mois $labelA exigeant : quelques ajustements ciblés vous permettront de retrouver l\'équilibre dès le mois prochain.';
    }

    // 2. Points forts & réussites (Compliments en premier)
    final compliments = <String>[];
    if (ecartSolde > 0) {
      compliments.add(
        'Votre solde net s\'est amélioré de ${MasroufiFormatters.formatMAD(ecartSolde)} par rapport à $labelB (passant à ${MasroufiFormatters.formatMAD(soldeA)}).',
      );
    } else if (soldeA > 0) {
      compliments.add(
        'Vous avez préservé un solde positif de ${MasroufiFormatters.formatMAD(soldeA)} (${tauxA.round()}% de taux d\'épargne).',
      );
    }

    if (ecartRevenus > 0) {
      compliments.add(
        'Vos revenus ont progressé de ${MasroufiFormatters.formatMAD(ecartRevenus)} en $labelA, renforçant votre marge de sécurité.',
      );
    }

    final catMapA = mA['categories'] as Map<String, dynamic>;
    final epargneVal = (catMapA['Épargne'] as num?)?.toDouble() ?? 0;
    if (epargneVal > 0) {
      compliments.add(
        'Excellente régularité : ${MasroufiFormatters.formatMAD(epargneVal)} mis de côté dans votre provision Épargne.',
      );
    }

    final reducedCats = catDiffs
        .where((c) => (c['ecart'] as num).toDouble() < -20)
        .toList()
      ..sort((a, b) =>
          (a['ecart'] as num).compareTo(b['ecart'] as num));

    if (reducedCats.isNotEmpty) {
      final topReduced = reducedCats.take(2).map((c) {
        final diffAbs = ((c['ecart'] as num).toDouble()).abs();
        return '${c['categorie']} (-${MasroufiFormatters.formatMAD(diffAbs)})';
      }).join(' et ');
      compliments.add(
        'Belles économies réalisées sur $topReduced par rapport à $labelB.',
      );
    }

    if (compliments.length < 2) {
      final underLimitCount = catDiffs.where((c) {
        final lim = (c['plafondMensuel'] as num?)?.toDouble();
        final spent = (c['montantA'] as num).toDouble();
        return lim != null && lim > 0 && spent > 0 && spent <= lim;
      }).length;
      if (underLimitCount > 0) {
        compliments.add(
          '$underLimitCount catégories ont respecté leur plafond mensuel en $labelA.',
        );
      } else {
        compliments.add(
          'Votre suivi régulier des dépenses en $labelA vous donne une vision claire pour optimiser le prochain mois.',
        );
      }
    }

    // 3. Conseils concrets (top 2-3 catégories en hausse ou hors plafond)
    final increasedCats = catDiffs
        .where((c) => (c['ecart'] as num).toDouble() > 0)
        .toList()
      ..sort((a, b) =>
          (b['ecart'] as num).compareTo(a['ecart'] as num));

    final overLimitCats = catDiffs.where((c) {
      final lim = (c['plafondMensuel'] as num?)?.toDouble();
      final spent = (c['montantA'] as num).toDouble();
      return lim != null && lim > 0 && spent > lim;
    }).toList()
      ..sort((a, b) {
        final overA = (a['montantA'] as num).toDouble() -
            (a['plafondMensuel'] as num).toDouble();
        final overB = (b['montantA'] as num).toDouble() -
            (b['plafondMensuel'] as num).toDouble();
        return overB.compareTo(overA);
      });

    final watched = <Map<String, dynamic>>[];
    for (final c in overLimitCats) {
      if (!watched.any((w) => w['categorie'] == c['categorie'])) {
        watched.add(c);
      }
    }
    for (final c in increasedCats) {
      if (watched.length >= 3) break;
      if (!watched.any((w) => w['categorie'] == c['categorie'])) {
        watched.add(c);
      }
    }
    if (watched.isEmpty) {
      final byAmount = [...catDiffs]
        ..sort((a, b) =>
            (b['montantA'] as num).compareTo(a['montantA'] as num));
      watched.addAll(
        byAmount.where((c) => (c['montantA'] as num).toDouble() > 0).take(2),
      );
    }

    final advice = <String>[];
    for (final c in watched.take(3)) {
      final name = c['categorie'] as String;
      final spentA = (c['montantA'] as num).toDouble();
      final diff = (c['ecart'] as num).toDouble();
      final limit = (c['plafondMensuel'] as num?)?.toDouble();
      advice.add(_buildCategoryTip(
        categoryName: name,
        spentA: spentA,
        diffFromB: diff,
        limit: limit,
        labelB: labelB,
      ));
    }

    if (advice.isEmpty) {
      advice.add(
        'Fixez un virement automatique vers Épargne dès réception de vos revenus (${MasroufiFormatters.formatMAD(revA)}) pour sécuriser votre objectif.',
      );
      advice.add(
        'Continuez à comparer vos postes variables chaque fin de mois pour anticiper les écarts.',
      );
    } else if (advice.length == 1 && depA > 0) {
      advice.add(
        'Visez une réduction de 5 à 10% sur vos dépenses variables le mois prochain pour renforcer votre épargne.',
      );
    }

    final focusCategory = watched.isNotEmpty
        ? watched.first['categorie'] as String
        : (service.categories.isNotEmpty
            ? service.categories.first.nom
            : 'Nourriture');

    return FinancialCoachAnalysis(
      headline: headline,
      compliments: compliments.take(3).toList(),
      advice: advice.take(3).toList(),
      focusCategory: focusCategory,
      isFromGemini: false,
      fallbackNote: fallbackNote,
    );
  }

  static String _buildCategoryTip({
    required String categoryName,
    required double spentA,
    required double diffFromB,
    required double? limit,
    required String labelB,
  }) {
    final spentStr = MasroufiFormatters.formatMAD(spentA);
    final diffStr = MasroufiFormatters.formatMAD(diffFromB, withSign: true);
    final overLimit = limit != null && limit > 0 && spentA > limit;
    final status = overLimit
        ? '($spentStr, au-dessus du plafond de ${MasroufiFormatters.formatMAD(limit)})'
        : diffFromB > 0
            ? '($spentStr, soit $diffStr vs $labelB)'
            : '($spentStr)';

    final lower = categoryName.toLowerCase();
    if (lower.contains('cadeau') || lower.contains('famille')) {
      return '$categoryName $status : prévoyez une enveloppe mensuelle dédiée avant les visites familiales afin d\'éviter les dépassements.';
    }
    if (lower.contains('nourriture')) {
      return '$categoryName $status : planifiez les menus de la semaine et regroupez les achats au souk et en grande surface pour réduire les achats impulsifs.';
    }
    if (lower.contains('diesel') || lower.contains('auto')) {
      return '$categoryName $status : regroupez vos déplacements hebdomadaires et vérifiez la pression des pneus pour optimiser la consommation.';
    }
    if (lower.contains('eau') || lower.contains('élec')) {
      return '$categoryName $status : surveillez les appareils en veille et l\'éclairage pour lisser la facture sur le trimestre.';
    }
    if (lower.contains('voyage') || lower.contains('aïd')) {
      return '$categoryName $status : alimentez cette provision de façon constante chaque mois pour absorber les pics saisonniers sans tension.';
    }
    if (lower.contains('femme') || lower.contains('hammam')) {
      return '$categoryName $status : définissez un budget confort hebdomadaire fixe pour garder ce poste sous contrôle.';
    }
    return '$categoryName $status : essayez de plafonner ce poste à ${MasroufiFormatters.formatMAD((limit ?? spentA * 0.9))} le mois prochain en fractionnant les dépenses non urgentes.';
  }

  static String _stripJsonFences(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.startsWith('```')) return trimmed;
    final lines = trimmed.split('\n');
    if (lines.length >= 2) {
      final withoutFirst = lines.skip(1).toList();
      if (withoutFirst.isNotEmpty && withoutFirst.last.trim().startsWith('```')) {
        withoutFirst.removeLast();
      }
      return withoutFirst.join('\n').trim();
    }
    return trimmed;
  }
}
