import 'package:flutter/material.dart';
import '../models/models.dart';
import '../screens/objectifs_screen.dart';
import '../services/budget_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_mapper.dart';

/// Écran 4 : Planification & Historique (Plafonds mensuels + Historique des mois).
class PlanifScreen extends StatelessWidget {
  final BudgetService service;
  final VoidCallback onNavigateToAccueil;

  const PlanifScreen({
    super.key,
    required this.service,
    required this.onNavigateToAccueil,
  });

  @override
  Widget build(BuildContext context) {
    final historyMonths = service.moisDisponibles
        .where((m) => m != service.moisActif)
        .toList()
        .reversed
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        const Text(
          'Planification & Historique',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: MasroufiColors.ink,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Ajustez vos plafonds mensuels et consultez vos bilans',
          style: TextStyle(fontSize: 11, color: MasroufiColors.muted),
        ),
        const SizedBox(height: 14),

        // Shortcut Card: Objectifs d'épargne & projets
        InkWell(
          key: const Key('planif_objectifs_shortcut'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => ObjectifsScreen.open(context, service: service),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: MasroufiColors.emeraldSoft.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: MasroufiColors.emeraldMa.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: MasroufiColors.emeraldMa,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.flag_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Objectifs & Projets',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: MasroufiColors.ink,
                        ),
                      ),
                      Text(
                        '${service.objectifs.length} objectifs • ${MasroufiFormatters.formatMAD(service.totalEpargneObjectifs)} épargnés',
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
                const Icon(
                  Icons.chevron_right_rounded,
                  color: MasroufiColors.emeraldMa,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Section 1: Plafonds mensuels
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Plafonds mensuels',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: MasroufiColors.ink,
                ),
              ),
            ),
            SizedBox(width: 8),
            Text(
              'Alertes & limites',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: MasroufiColors.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        ...service.categories.map((cat) => _CategoryLimitCard(
              key: ValueKey(cat.id),
              cat: cat,
              service: service,
            )),

        const SizedBox(height: 14),

        // Section 2: Historique des mois
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Historique des mois',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: MasroufiColors.ink,
                ),
              ),
            ),
            SizedBox(width: 8),
            Text(
              'Toucher pour ouvrir',
              style: TextStyle(fontSize: 11, color: MasroufiColors.muted),
            ),
          ],
        ),
        const SizedBox(height: 10),

        ...historyMonths.map((period) {
          final rev = service.calculerRevenuTotal(period.mois, period.annee);
          final dep = service.calculerDepensesTotales(period.mois, period.annee);
          final solde = rev - dep;
          final positive = solde >= 0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                service.setMoisActif(period);
                onNavigateToAccueil();
              },
              child: Container(
                decoration: MasroufiTheme.m3CardDecoration(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded,
                                  size: 16, color: MasroufiColors.emeraldMa),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  MasroufiFormatters.formatMonthYear(
                                      period.mois, period.annee),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: MasroufiColors.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: positive
                                ? MasroufiColors.emeraldSoft
                                : MasroufiColors.terracottaSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            MasroufiFormatters.formatMAD(solde, withSign: true),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: positive
                                  ? MasroufiColors.emeraldMa
                                  : MasroufiColors.terracotta,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _HistoryMiniBox(
                            label: 'Revenus',
                            value: MasroufiFormatters.formatMAD(rev),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _HistoryMiniBox(
                            label: 'Dépenses',
                            value: MasroufiFormatters.formatMAD(dep),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _CategoryLimitCard extends StatefulWidget {
  final Categorie cat;
  final BudgetService service;

  const _CategoryLimitCard({super.key, required this.cat, required this.service});

  @override
  State<_CategoryLimitCard> createState() => _CategoryLimitCardState();
}

class _CategoryLimitCardState extends State<_CategoryLimitCard> {
  late TextEditingController _numCtrl;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _numCtrl = TextEditingController(
      text: (widget.cat.plafondMensuel ?? 500).round().toString(),
    );
    _focusNode = FocusNode()..addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus) {
      _commitInput(_numCtrl.text);
    }
  }

  void _commitInput(String txt) {
    final parsed = double.tryParse(txt.replaceAll(',', '.').trim());
    if (parsed != null && parsed >= 50) {
      widget.service.fixerPlafond(widget.cat.id, parsed);
    } else {
      _numCtrl.text = (widget.cat.plafondMensuel ?? 500).round().toString();
    }
  }

  @override
  void didUpdateWidget(covariant _CategoryLimitCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focusNode.hasFocus) {
      final newVal = (widget.cat.plafondMensuel ?? 500).round().toString();
      if (_numCtrl.text != newVal) {
        _numCtrl.text = newVal;
      }
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _numCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final limit = (widget.cat.plafondMensuel ?? 500).clamp(100.0, 5000.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: MasroufiTheme.m3CardDecoration(),
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: MasroufiColors.emeraldSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    MasroufiIcons.fromCode(widget.cat.iconeCode),
                    size: 16,
                    color: MasroufiColors.emeraldMa,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.cat.nom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: MasroufiColors.ink,
                        ),
                      ),
                      Text(
                        widget.cat.estProvision ? 'Provision' : 'Courante',
                        style: const TextStyle(
                          fontSize: 10,
                          color: MasroufiColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'Alerte',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: MasroufiColors.muted,
                  ),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  height: 28,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Switch(
                      value: widget.cat.alerteActivee,
                      activeThumbColor: Colors.white,
                      activeTrackColor: MasroufiColors.emeraldMa,
                      onChanged: (_) {
                        widget.service.basculerAlerteCategorie(widget.cat.id);
                        final enabled = widget.cat.alerteActivee;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              enabled
                                  ? 'Alerte activée pour ${widget.cat.nom}'
                                  : 'Alerte désactivée pour ${widget.cat.nom}',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: MasroufiColors.emeraldMa,
                      inactiveTrackColor: const Color(0xFFE7E5E4),
                      thumbColor: MasroufiColors.emeraldMa,
                      overlayColor:
                          MasroufiColors.emeraldMa.withValues(alpha: 0.14),
                      trackHeight: 5,
                    ),
                    child: Slider(
                      min: 100,
                      max: 5000,
                      divisions: 98,
                      value: limit,
                      onChanged: (val) {
                        final rounded = (val / 50).round() * 50.0;
                        widget.service.fixerPlafond(widget.cat.id, rounded);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: MasroufiColors.canvas,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: MasroufiColors.borderSubtle),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 46,
                        child: TextField(
                          controller: _numCtrl,
                          focusNode: _focusNode,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: MasroufiColors.ink,
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (txt) {
                            final v = double.tryParse(
                                txt.replaceAll(',', '.').trim());
                            if (v != null && v >= 50) {
                              widget.service.fixerPlafond(widget.cat.id, v);
                            }
                          },
                          onSubmitted: _commitInput,
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Text(
                        'MAD',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: MasroufiColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryMiniBox extends StatelessWidget {
  final String label;
  final String value;

  const _HistoryMiniBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: MasroufiColors.canvas,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: MasroufiColors.muted),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: MasroufiColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
