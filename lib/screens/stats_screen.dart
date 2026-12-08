import 'package:flutter/material.dart';
import '../data/initial_data.dart';
import '../services/ai_financial_coach_service.dart';
import '../services/budget_service.dart';
import '../services/stats_export_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';
import '../widgets/charts.dart';

/// Écran 5 : Statistiques & Comparaison de deux mois.
class StatsScreen extends StatefulWidget {
  final BudgetService service;
  final AiFinancialCoachService? coachService;

  const StatsScreen({
    super.key,
    required this.service,
    this.coachService,
  });

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _isDoughnut = true;
  MoisAnnee _compareA = const MoisAnnee(11, 2026);
  MoisAnnee _compareB = const MoisAnnee(10, 2026);

  late final AiFinancialCoachService _coachService;
  FinancialCoachAnalysis? _coachAnalysis;
  bool _isAnalyzing = false;
  bool _isExporting = false;
  String? _geminiApiKey;

  @override
  void initState() {
    super.initState();
    _coachService = widget.coachService ?? AiFinancialCoachService();
  }

  Future<void> _runCoachAnalysis() async {
    if (_isAnalyzing) return;
    setState(() => _isAnalyzing = true);
    try {
      final result = await _coachService.analyzeComparison(
        service: widget.service,
        monthA: _compareA,
        monthB: _compareB,
        apiKeyOverride: _geminiApiKey,
      );
      if (!mounted) return;
      setState(() {
        _coachAnalysis = result;
        _isAnalyzing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isAnalyzing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de générer l\'analyse pour le moment.'),
        ),
      );
    }
  }

  Future<void> _openApiKeyDialog() async {
    final ctrl = TextEditingController(text: _geminiApiKey ?? '');
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Clé API Gemini (optionnel)',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Entrez votre clé Gemini pour utiliser l\'IA en ligne. Sans clé, le coach utilise l\'analyse locale intelligente.',
              style: TextStyle(fontSize: 12, color: MasroufiColors.muted),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'AIza...',
                filled: true,
                fillColor: MasroufiColors.canvas,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            style: FilledButton.styleFrom(
              backgroundColor: MasroufiColors.emeraldMa,
            ),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (saved != null && mounted) {
      setState(() {
        _geminiApiKey = saved.isEmpty ? null : saved;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _geminiApiKey != null
                ? 'Clé Gemini enregistrée pour cette session'
                : 'Clé Gemini supprimée (mode analyse locale)',
          ),
        ),
      );
    }
  }

  Future<void> _exportStats({required bool asPdf}) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final active = widget.service.moisActif;

    try {
      final result = asPdf
          ? await StatsExportService.exportPdf(
              service: widget.service,
              activePeriod: active,
              compareA: _compareA,
              compareB: _compareB,
            )
          : await StatsExportService.exportCsv(
              service: widget.service,
              activePeriod: active,
              compareA: _compareA,
              compareB: _compareB,
            );

      if (!mounted) return;
      navigator.pop();
      final label = asPdf ? 'PDF' : 'CSV';
      final msg = result.triggeredBrowserDownload
          ? 'Fichier $label téléchargé : ${result.fileName}'
          : 'Fichier $label enregistré : ${result.savedPath ?? result.fileName}';
      messenger.showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Échec de l\'export : $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  void _showExportSheet() {
    final active = widget.service.moisActif;
    final monthLabel =
        MasroufiFormatters.formatMonthYear(active.mois, active.annee);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Exporter les statistiques',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: MasroufiColors.ink,
                          ),
                        ),
                        Text(
                          'Rapport complet pour $monthLabel',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: MasroufiColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey.shade100,
                    ),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: MasroufiColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _ExportFormatTile(
                key: const Key('export_pdf_button'),
                icon: Icons.picture_as_pdf_rounded,
                iconColor: MasroufiColors.terracotta,
                iconBg: MasroufiColors.terracottaSoft,
                title: 'Télécharger en PDF (.pdf)',
                subtitle:
                    'Synthèse KPI, répartition par catégorie et comparaison des mois',
                onTap: () => _exportStats(asPdf: true),
              ),
              const SizedBox(height: 10),
              _ExportFormatTile(
                key: const Key('export_csv_button'),
                icon: Icons.table_chart_rounded,
                iconColor: MasroufiColors.emeraldMa,
                iconBg: MasroufiColors.emeraldSoft,
                title: 'Télécharger en CSV (.csv)',
                subtitle:
                    'Données tabulaires compatibles Excel et Google Sheets',
                onTap: () => _exportStats(asPdf: false),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.service.moisActif;
    final solde = widget.service.calculerSoldeRestant(active.mois, active.annee);
    final savingsRate =
        widget.service.calculerTauxEpargne(active.mois, active.annee);

    // Répartition des dépenses par catégorie
    final spendingMap =
        widget.service.getDepensesParCategorie(active.mois, active.annee);
    final knownIds = widget.service.categories.map((c) => c.id).toSet();
    final unknownTotal = spendingMap.entries
        .where((e) => !knownIds.contains(e.key) && e.value > 0)
        .fold<double>(0, (sum, e) => sum + e.value);
    final rawItems = [
      ...widget.service.categories
          .map((c) => MapEntry(c.nom, spendingMap[c.id] ?? 0))
          .where((e) => e.value > 0),
      if (unknownTotal > 0) MapEntry('Autre', unknownTotal),
    ]..sort((a, b) => b.value.compareTo(a.value));

    final chartEntries = List.generate(rawItems.length, (i) {
      final hex = InitialMasroufiData.chartPaletteHex[
          i % InitialMasroufiData.chartPaletteHex.length];
      return CategoryChartEntry(
        label: rawItems[i].key,
        value: rawItems[i].value,
        color: MasroufiFormatters.parseHexColor(hex),
      );
    });

    // Comparer deux mois via BudgetService.comparerMois
    final cmp = widget.service.comparerMois(
      _compareA.mois,
      _compareB.mois,
      annee1: _compareA.annee,
      annee2: _compareB.annee,
    );
    final mA = cmp['mois1'] as Map<String, dynamic>;
    final mB = cmp['mois2'] as Map<String, dynamic>;

    final monthsDesc = widget.service.moisDisponibles.reversed.toList();
    final hasGeminiKey = (_geminiApiKey?.isNotEmpty ?? false) ||
        AiFinancialCoachService.compileTimeApiKey.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Statistiques',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: MasroufiColors.ink,
                    ),
                  ),
                  Text(
                    MasroufiFormatters.formatMonthYear(
                        active.mois, active.annee),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: MasroufiColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonalIcon(
              key: const Key('stats_export_button'),
              onPressed: _isExporting ? null : _showExportSheet,
              icon: const Icon(Icons.download_rounded, size: 16),
              label: const Text(
                'Exporter',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: MasroufiColors.emeraldSoft,
                foregroundColor: MasroufiColors.emeraldMa,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // KPI Card: Taux d'épargne (%)
        Container(
          decoration: MasroufiTheme.m3CardDecoration(),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TAUX D\'ÉPARGNE (%)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: MasroufiColors.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${savingsRate.round()}%',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 12,
                          color: MasroufiColors.muted,
                        ),
                        children: [
                          TextSpan(
                            text: MasroufiFormatters.formatMAD(solde),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: solde >= 0
                                  ? MasroufiColors.emeraldMa
                                  : MasroufiColors.terracotta,
                            ),
                          ),
                          TextSpan(
                            text: solde >= 0
                                ? ' économisés ce mois'
                                : ' de dépassement',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SavingsRingWidget(
                rate: savingsRate,
                isPositive: solde >= 0,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Category Spending Chart Card
        Container(
          decoration: MasroufiTheme.m3CardDecoration(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Répartition des dépenses',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: MasroufiColors.ink,
                          ),
                        ),
                        Text(
                          'Par catégorie',
                          style: TextStyle(
                              fontSize: 11, color: MasroufiColors.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _ChartToggleBtn(
                          label: 'Camembert',
                          active: _isDoughnut,
                          onTap: () => setState(() => _isDoughnut = true),
                        ),
                        _ChartToggleBtn(
                          label: 'Barres',
                          active: !_isDoughnut,
                          onTap: () => setState(() => _isDoughnut = false),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isDoughnut)
                CategoryDoughnutChart(entries: chartEntries)
              else
                CategoryBarChart(entries: chartEntries),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Comparer deux mois
        Container(
          decoration: MasroufiTheme.m3CardDecoration(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Comparer deux mois',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: MasroufiColors.ink,
                ),
              ),
              const Text(
                'Revenus, dépenses & solde côte à côte',
                style: TextStyle(fontSize: 11, color: MasroufiColors.muted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MonthDropdown(
                      label: 'Mois A',
                      labelColor: MasroufiColors.emeraldMa,
                      value: _compareA,
                      items: monthsDesc,
                      onChanged: (v) => setState(() {
                        _compareA = v;
                        _coachAnalysis = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MonthDropdown(
                      label: 'Mois B',
                      labelColor: MasroufiColors.amberMa,
                      value: _compareB,
                      items: monthsDesc,
                      onChanged: (v) => setState(() {
                        _compareB = v;
                        _coachAnalysis = null;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              MonthCompareBarChart(
                labelA: MasroufiFormatters.formatMonthYear(
                    _compareA.mois, _compareA.annee),
                labelB: MasroufiFormatters.formatMonthYear(
                    _compareB.mois, _compareB.annee),
                revA: (mA['revenus'] as num).toDouble(),
                depA: (mA['depenses'] as num).toDouble(),
                soldeA: (mA['solde'] as num).toDouble(),
                revB: (mB['revenus'] as num).toDouble(),
                depB: (mB['depenses'] as num).toDouble(),
                soldeB: (mB['solde'] as num).toDouble(),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: MasroufiColors.borderSubtle),
              const SizedBox(height: 14),

              // Coach Financier IA
              _CoachSection(
                analysis: _coachAnalysis,
                isLoading: _isAnalyzing,
                hasGeminiKey: hasGeminiKey,
                onAnalyze: _runCoachAnalysis,
                onConfigureKey: _openApiKeyDialog,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExportFormatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ExportFormatTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MasroufiColors.canvas,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: MasroufiColors.borderSubtle),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: MasroufiColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.download_rounded,
                size: 18,
                color: MasroufiColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoachSection extends StatelessWidget {
  final FinancialCoachAnalysis? analysis;
  final bool isLoading;
  final bool hasGeminiKey;
  final VoidCallback onAnalyze;
  final VoidCallback onConfigureKey;

  const _CoachSection({
    required this.analysis,
    required this.isLoading,
    required this.hasGeminiKey,
    required this.onAnalyze,
    required this.onConfigureKey,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('ai_coach_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: MasroufiColors.emeraldSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 17,
                color: MasroufiColors.emeraldMa,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Coach Financier IA',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: MasroufiColors.ink,
                    ),
                  ),
                  Text(
                    hasGeminiKey
                        ? 'Propulsé par Gemini • Conseils personnalisés'
                        : 'Bilan bienveillant & conseils sur mesure',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: MasroufiColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onConfigureKey,
              tooltip: 'Configurer la clé Gemini',
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.key_rounded,
                size: 17,
                color: hasGeminiKey
                    ? MasroufiColors.emeraldMa
                    : MasroufiColors.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (isLoading)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
            decoration: BoxDecoration(
              color: MasroufiColors.canvas,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: MasroufiColors.borderSubtle),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: MasroufiColors.emeraldMa,
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  'Analyse de vos deux mois en cours...',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: MasroufiColors.ink,
                  ),
                ),
              ],
            ),
          )
        else if (analysis == null)
          FilledButton.icon(
            key: const Key('analyze_coach_button'),
            onPressed: onAnalyze,
            icon: const Icon(Icons.auto_awesome_rounded, size: 17),
            label: const Text(
              'Analyser avec le Coach IA',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: MasroufiColors.emeraldMa,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          )
        else
          _CoachAnalysisResultView(
            analysis: analysis!,
            onRefresh: onAnalyze,
          ),
      ],
    );
  }
}

class _CoachAnalysisResultView extends StatelessWidget {
  final FinancialCoachAnalysis analysis;
  final VoidCallback onRefresh;

  const _CoachAnalysisResultView({
    required this.analysis,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Headline banner
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: MasroufiColors.emeraldSoft.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: MasroufiColors.emeraldMa.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        analysis.isFromGemini ? 'Gemini AI' : 'Coach Masroufi',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: MasroufiColors.emeraldMa,
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: onRefresh,
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.refresh_rounded,
                              size: 13,
                              color: MasroufiColors.emeraldMa,
                            ),
                            SizedBox(width: 3),
                            Text(
                              'Réanalyser',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: MasroufiColors.emeraldMa,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                analysis.headline,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: MasroufiColors.ink,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Compliments / Wins
        const Text(
          'Points forts & réussites',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: MasroufiColors.emeraldMa,
          ),
        ),
        const SizedBox(height: 6),
        ...analysis.compliments.map(
          (win) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 15,
                    color: MasroufiColors.emeraldMa,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    win,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: MasroufiColors.ink,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Actionable Advice
        const Text(
          'Conseils pour le mois prochain',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: MasroufiColors.amberMa,
          ),
        ),
        const SizedBox(height: 6),
        ...analysis.advice.map(
          (tip) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: MasroufiColors.canvas,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: MasroufiColors.borderSubtle),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 15,
                      color: MasroufiColors.amberMa,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tip,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: MasroufiColors.ink,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),

        // Focus Category badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: MasroufiColors.amberSoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: MasroufiColors.amberMa.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.visibility_rounded,
                size: 16,
                color: MasroufiColors.amberMa,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Catégorie à surveiller : ',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    Text(
                      analysis.focusCategory,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: MasroufiColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        if (analysis.fallbackNote != null) ...[
          const SizedBox(height: 8),
          Text(
            analysis.fallbackNote!,
            style: const TextStyle(
              fontSize: 10,
              fontStyle: FontStyle.italic,
              color: MasroufiColors.muted,
            ),
          ),
        ],
      ],
    );
  }
}

class _ChartToggleBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ChartToggleBtn({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: active ? MasroufiColors.emeraldMa : MasroufiColors.muted,
          ),
        ),
      ),
    );
  }
}

class _MonthDropdown extends StatelessWidget {
  final String label;
  final Color labelColor;
  final MoisAnnee value;
  final List<MoisAnnee> items;
  final ValueChanged<MoisAnnee> onChanged;

  const _MonthDropdown({
    required this.label,
    required this.labelColor,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<MoisAnnee>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: MasroufiColors.canvas,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: MasroufiColors.borderSubtle),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: MasroufiColors.borderSubtle),
            ),
          ),
          items: items
              .map(
                (m) => DropdownMenuItem(
                  value: m,
                  child: Text(
                    MasroufiFormatters.formatMonthYear(m.mois, m.annee),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: MasroufiColors.ink,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}
