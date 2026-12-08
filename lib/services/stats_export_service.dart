import 'dart:convert';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/models.dart';
import '../utils/file_downloader.dart';
import '../utils/formatters.dart';
import 'budget_service.dart';

/// Service de génération et téléchargement des statistiques en PDF et CSV.
class StatsExportService {
  StatsExportService._();

  static String buildBaseFileName(MoisAnnee period) {
    final m = period.mois.toString().padLeft(2, '0');
    return 'masroufi_stats_${period.annee}_$m';
  }

  /// Construit le contenu CSV (UTF-8 avec BOM pour Excel) des statistiques du mois.
  static Uint8List buildCsvBytes({
    required BudgetService service,
    required MoisAnnee activePeriod,
    required MoisAnnee compareA,
    required MoisAnnee compareB,
  }) {
    final buffer = StringBuffer();
    final activeLabel =
        MasroufiFormatters.formatMonthYear(activePeriod.mois, activePeriod.annee);

    final revTotal =
        service.calculerRevenuTotal(activePeriod.mois, activePeriod.annee);
    final revFixe =
        service.calculerRevenuFixe(activePeriod.mois, activePeriod.annee);
    final revPonctuel =
        service.calculerRevenuPonctuel(activePeriod.mois, activePeriod.annee);
    final depTotal =
        service.calculerDepensesTotales(activePeriod.mois, activePeriod.annee);
    final solde =
        service.calculerSoldeRestant(activePeriod.mois, activePeriod.annee);
    final tauxEpargne =
        service.calculerTauxEpargne(activePeriod.mois, activePeriod.annee);

    void writeRow(List<Object?> cells) {
      buffer.writeln(cells.map((c) => _escapeCsv(c?.toString() ?? '')).join(','));
    }

    // Section 1 : Résumé mensuel
    writeRow(['Section', 'Indicateur', 'Valeur', 'Unité']);
    writeRow(['Résumé ($activeLabel)', 'Revenus Totaux', revTotal.round(), 'MAD']);
    writeRow(['Résumé ($activeLabel)', 'Revenus Fixes', revFixe.round(), 'MAD']);
    writeRow(
        ['Résumé ($activeLabel)', 'Primes & Ponctuels', revPonctuel.round(), 'MAD']);
    writeRow(
        ['Résumé ($activeLabel)', 'Dépenses Totales', depTotal.round(), 'MAD']);
    writeRow(['Résumé ($activeLabel)', 'Solde Restant', solde.round(), 'MAD']);
    writeRow([
      'Résumé ($activeLabel)',
      'Taux d\'épargne',
      tauxEpargne.round(),
      '%',
    ]);
    buffer.writeln();

    // Section 2 : Répartition par catégorie
    writeRow(['Catégorie', 'Type', 'Dépensé (MAD)', 'Plafond (MAD)', 'Utilisation (%)']);
    final spendingMap =
        service.getDepensesParCategorie(activePeriod.mois, activePeriod.annee);
    final categoriesSorted = [...service.categories]..sort(
        (a, b) => (spendingMap[b.id] ?? 0).compareTo(spendingMap[a.id] ?? 0),
      );
    for (final cat in categoriesSorted) {
      final spent = spendingMap[cat.id] ?? 0;
      final limit = cat.plafondMensuel ?? 0;
      final pct = limit > 0 ? ((spent / limit) * 100).round() : 0;
      writeRow([
        cat.nom,
        cat.estProvision ? 'Provision' : 'Courante',
        spent.round(),
        limit > 0 ? limit.round() : '-',
        limit > 0 ? '$pct%' : '-',
      ]);
    }
    buffer.writeln();

    // Section 3 : Comparaison de deux mois
    final cmp = service.comparerMois(
      compareA.mois,
      compareB.mois,
      annee1: compareA.annee,
      annee2: compareB.annee,
    );
    final mA = cmp['mois1'] as Map<String, dynamic>;
    final mB = cmp['mois2'] as Map<String, dynamic>;
    final labelA =
        MasroufiFormatters.formatMonthYear(compareA.mois, compareA.annee);
    final labelB =
        MasroufiFormatters.formatMonthYear(compareB.mois, compareB.annee);

    writeRow(['Comparaison', labelA, labelB, 'Écart (A - B)']);
    writeRow([
      'Revenus (MAD)',
      (mA['revenus'] as num).round(),
      (mB['revenus'] as num).round(),
      (cmp['ecartRevenus'] as num).round(),
    ]);
    writeRow([
      'Dépenses (MAD)',
      (mA['depenses'] as num).round(),
      (mB['depenses'] as num).round(),
      (cmp['ecartDepenses'] as num).round(),
    ]);
    writeRow([
      'Solde (MAD)',
      (mA['solde'] as num).round(),
      (mB['solde'] as num).round(),
      (cmp['ecartSolde'] as num).round(),
    ]);
    buffer.writeln();

    // Section 4 : Opérations du mois
    writeRow(['Date', 'Catégorie', 'Description', 'Montant (MAD)']);
    final expenses =
        service.getDepensesDuMois(activePeriod.mois, activePeriod.annee);
    for (final Depense exp in expenses) {
      final cat = service.getCategorieById(exp.categorieId);
      writeRow([
        MasroufiFormatters.formatInputDate(exp.date),
        cat.nom,
        exp.description ?? cat.nom,
        exp.montant.round(),
      ]);
    }

    final utf8Bytes = utf8.encode(buffer.toString());
    // Préfixer le BOM UTF-8 pour une ouverture correcte des accents dans Excel.
    return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8Bytes]);
  }

  /// Construit un rapport PDF structuré des statistiques du mois.
  static Future<Uint8List> buildPdfBytes({
    required BudgetService service,
    required MoisAnnee activePeriod,
    required MoisAnnee compareA,
    required MoisAnnee compareB,
  }) async {
    final doc = pw.Document(
      title: 'Masroufi - Statistiques ${MasroufiFormatters.formatMonthYear(activePeriod.mois, activePeriod.annee)}',
      author: 'Masroufi',
    );

    final activeLabel = _pdfSafe(
      MasroufiFormatters.formatMonthYear(activePeriod.mois, activePeriod.annee),
    );
    final revTotal =
        service.calculerRevenuTotal(activePeriod.mois, activePeriod.annee);
    final depTotal =
        service.calculerDepensesTotales(activePeriod.mois, activePeriod.annee);
    final solde =
        service.calculerSoldeRestant(activePeriod.mois, activePeriod.annee);
    final savingsRate =
        service.calculerTauxEpargne(activePeriod.mois, activePeriod.annee);

    final spendingMap =
        service.getDepensesParCategorie(activePeriod.mois, activePeriod.annee);
    final categoryRows = [...service.categories]
      ..sort(
        (a, b) => (spendingMap[b.id] ?? 0).compareTo(spendingMap[a.id] ?? 0),
      );

    final cmp = service.comparerMois(
      compareA.mois,
      compareB.mois,
      annee1: compareA.annee,
      annee2: compareB.annee,
    );
    final mA = cmp['mois1'] as Map<String, dynamic>;
    final mB = cmp['mois2'] as Map<String, dynamic>;
    final labelA = _pdfSafe(
      MasroufiFormatters.formatMonthYear(compareA.mois, compareA.annee),
    );
    final labelB = _pdfSafe(
      MasroufiFormatters.formatMonthYear(compareB.mois, compareB.annee),
    );

    const emerald = PdfColor.fromInt(0xFF0D6E52);
    const emeraldSoft = PdfColor.fromInt(0xFFE6F2EE);
    const canvas = PdfColor.fromInt(0xFFFAF8F5);
    const ink = PdfColor.fromInt(0xFF1A2421);
    const muted = PdfColor.fromInt(0xFF64726D);
    const border = PdfColor.fromInt(0xFFEAE6DF);
    const terracotta = PdfColor.fromInt(0xFFD94E4E);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          // Bannière d'en-tête
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: emerald,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Masroufi - Rapport Statistique',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Période analysée : $activeLabel',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: pw.BoxDecoration(
                    color: emeraldSoft,
                    borderRadius: pw.BorderRadius.circular(99),
                  ),
                  child: pw.Text(
                    'Épargne : ${savingsRate.round()}%',
                    style: pw.TextStyle(
                      color: emerald,
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // Cartes KPI
          pw.Row(
            children: [
              pw.Expanded(
                child: _pdfKpiBox(
                  label: 'Revenus Totaux',
                  value: _pdfSafe(MasroufiFormatters.formatMAD(revTotal)),
                  color: emerald,
                  bg: canvas,
                  border: border,
                  muted: muted,
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: _pdfKpiBox(
                  label: 'Dépenses Totales',
                  value: _pdfSafe(MasroufiFormatters.formatMAD(depTotal)),
                  color: ink,
                  bg: canvas,
                  border: border,
                  muted: muted,
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: _pdfKpiBox(
                  label: 'Solde Restant',
                  value: _pdfSafe(MasroufiFormatters.formatMAD(solde)),
                  color: solde >= 0 ? emerald : terracotta,
                  bg: canvas,
                  border: border,
                  muted: muted,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 18),

          // Tableau Répartition par catégorie
          pw.Text(
            'Répartition des dépenses par catégorie',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: ink,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 9.5,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(color: emerald),
            cellStyle: const pw.TextStyle(fontSize: 9, color: ink),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            oddRowDecoration: const pw.BoxDecoration(color: canvas),
            headers: ['Catégorie', 'Type', 'Dépensé', 'Plafond', 'Utilisation'],
            data: categoryRows.map((cat) {
              final spent = spendingMap[cat.id] ?? 0;
              final limit = cat.plafondMensuel ?? 0;
              final pct = limit > 0 ? '${((spent / limit) * 100).round()}%' : '-';
              return [
                _pdfSafe(cat.nom),
                cat.estProvision ? 'Provision' : 'Courante',
                _pdfSafe(MasroufiFormatters.formatMAD(spent)),
                limit > 0
                    ? _pdfSafe(MasroufiFormatters.formatMAD(limit))
                    : '-',
                pct,
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 18),

          // Comparaison de deux mois
          pw.Text(
            'Comparaison : $labelA vs $labelB',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: ink,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 9.5,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(color: ink),
            cellStyle: const pw.TextStyle(fontSize: 9, color: ink),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            oddRowDecoration: const pw.BoxDecoration(color: canvas),
            headers: ['Indicateur', labelA, labelB, 'Écart (A - B)'],
            data: [
              [
                'Revenus',
                _pdfSafe(MasroufiFormatters.formatMAD(
                    (mA['revenus'] as num).toDouble())),
                _pdfSafe(MasroufiFormatters.formatMAD(
                    (mB['revenus'] as num).toDouble())),
                _pdfSafe(MasroufiFormatters.formatMAD(
                    (cmp['ecartRevenus'] as num).toDouble(),
                    withSign: true)),
              ],
              [
                'Dépenses',
                _pdfSafe(MasroufiFormatters.formatMAD(
                    (mA['depenses'] as num).toDouble())),
                _pdfSafe(MasroufiFormatters.formatMAD(
                    (mB['depenses'] as num).toDouble())),
                _pdfSafe(MasroufiFormatters.formatMAD(
                    (cmp['ecartDepenses'] as num).toDouble(),
                    withSign: true)),
              ],
              [
                'Solde',
                _pdfSafe(MasroufiFormatters.formatMAD(
                    (mA['solde'] as num).toDouble())),
                _pdfSafe(MasroufiFormatters.formatMAD(
                    (mB['solde'] as num).toDouble())),
                _pdfSafe(MasroufiFormatters.formatMAD(
                    (cmp['ecartSolde'] as num).toDouble(),
                    withSign: true)),
              ],
            ],
          ),
        ],
      ),
    );

    return doc.save();
  }

  static Future<FileSaveResult> exportCsv({
    required BudgetService service,
    required MoisAnnee activePeriod,
    required MoisAnnee compareA,
    required MoisAnnee compareB,
  }) async {
    final bytes = buildCsvBytes(
      service: service,
      activePeriod: activePeriod,
      compareA: compareA,
      compareB: compareB,
    );
    return saveExportedFile(
      bytes: bytes,
      fileName: '${buildBaseFileName(activePeriod)}.csv',
      mimeType: 'text/csv;charset=utf-8',
    );
  }

  static Future<FileSaveResult> exportPdf({
    required BudgetService service,
    required MoisAnnee activePeriod,
    required MoisAnnee compareA,
    required MoisAnnee compareB,
  }) async {
    final bytes = await buildPdfBytes(
      service: service,
      activePeriod: activePeriod,
      compareA: compareA,
      compareB: compareB,
    );
    return saveExportedFile(
      bytes: bytes,
      fileName: '${buildBaseFileName(activePeriod)}.pdf',
      mimeType: 'application/pdf',
    );
  }

  static pw.Widget _pdfKpiBox({
    required String label,
    required String value,
    required PdfColor color,
    required PdfColor bg,
    required PdfColor border,
    required PdfColor muted,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: bg,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: border),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(fontSize: 8.5, color: muted),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  static String _escapeCsv(String value) {
    final needsQuotes =
        value.contains(',') || value.contains('"') || value.contains('\n');
    if (!needsQuotes) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  /// Normalise quelques caractères hors WinAnsi/Latin-1 pour Helvetica PDF.
  static String _pdfSafe(String input) {
    return input
        .replaceAll('’', "'")
        .replaceAll('‘', "'")
        .replaceAll('“', '"')
        .replaceAll('”', '"')
        .replaceAll('œ', 'oe')
        .replaceAll('Œ', 'OE')
        .replaceAll('—', '-')
        .replaceAll('–', '-')
        .replaceAll('•', '-');
  }
}
