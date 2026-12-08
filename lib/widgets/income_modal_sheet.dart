import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/budget_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';
import 'quick_add_sheet.dart';

/// Bottom sheet « Gestion des Revenus » (Fixe mensuel & Primes ponctuelles).
class IncomeModalSheet extends StatefulWidget {
  final BudgetService service;

  const IncomeModalSheet({super.key, required this.service});

  static Future<void> show(
    BuildContext context, {
    required BudgetService service,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => IncomeModalSheet(service: service),
    );
  }

  @override
  State<IncomeModalSheet> createState() => _IncomeModalSheetState();
}

class _IncomeModalSheetState extends State<IncomeModalSheet> {
  late TextEditingController _fixedCtrl;
  late TextEditingController _bonusCtrl;

  @override
  void initState() {
    super.initState();
    final active = widget.service.moisActif;
    _fixedCtrl = TextEditingController(
      text: widget.service
          .calculerRevenuFixe(active.mois, active.annee)
          .round()
          .toString(),
    );
    _bonusCtrl = TextEditingController(
      text: widget.service
          .calculerRevenuPonctuel(active.mois, active.annee)
          .round()
          .toString(),
    );
  }

  @override
  void dispose() {
    _fixedCtrl.dispose();
    _bonusCtrl.dispose();
    super.dispose();
  }

  void _updateIncomes() {
    final active = widget.service.moisActif;
    final fixed = (double.tryParse(_fixedCtrl.text.replaceAll(',', '.').trim()) ?? 0)
        .clamp(0, 1000000)
        .toDouble();
    final bonus = (double.tryParse(_bonusCtrl.text.replaceAll(',', '.').trim()) ?? 0)
        .clamp(0, 1000000)
        .toDouble();

    widget.service.mettreAJourRevenusMensuels(
      active.mois,
      active.annee,
      fixed,
      bonus,
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Revenus mis à jour')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final active = widget.service.moisActif;
    final monthLabel =
        MasroufiFormatters.formatMonthYear(active.mois, active.annee);
    final entries = widget.service.getRevenusDuMois(active.mois, active.annee);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gestion des Revenus',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: MasroufiColors.ink,
                        ),
                      ),
                      Text(
                        monthLabel,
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
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.grey.shade100,
                  ),
                  icon: const Icon(Icons.close_rounded,
                      size: 18, color: MasroufiColors.muted),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: MasroufiColors.borderSubtle),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Revenu Fixe Mensuel (MAD)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: MasroufiColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _fixedCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: MasroufiColors.canvas,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: MasroufiColors.borderSubtle),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: MasroufiColors.borderSubtle),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Primes & Ponctuels (MAD)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: MasroufiColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _bonusCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: MasroufiColors.canvas,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: MasroufiColors.borderSubtle),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: MasroufiColors.borderSubtle),
                      ),
                    ),
                  ),
                  if (entries.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Entrées du mois',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.muted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...entries.map((r) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: MasroufiColors.canvas,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  r.type == TypeRevenu.FIXE
                                      ? Icons.work_outline_rounded
                                      : Icons.auto_awesome_rounded,
                                  size: 16,
                                  color: MasroufiColors.emeraldMa,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    r.source,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: MasroufiColors.ink,
                                    ),
                                  ),
                                ),
                                Text(
                                  MasroufiFormatters.formatMAD(r.montant,
                                      withSign: true),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: MasroufiColors.emeraldMa,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            QuickAddSheet.show(
                              context,
                              service: widget.service,
                              initialIsIncome: true,
                              initialIncomeType: TypeRevenu.PONCTUEL,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: MasroufiColors.emeraldMa,
                            side: const BorderSide(
                                color: MasroufiColors.emeraldMa),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            '+ Ajouter une prime',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: _updateIncomes,
                          style: FilledButton.styleFrom(
                            backgroundColor: MasroufiColors.emeraldMa,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Mettre à jour',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
