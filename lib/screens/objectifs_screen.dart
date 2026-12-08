import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/budget_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_mapper.dart';
import '../widgets/objectif_modal_sheet.dart';
import '../widgets/zellige_pattern.dart';

/// Écran dédié aux Objectifs financiers (voyage, voiture, maison, achats...).
class ObjectifsScreen extends StatefulWidget {
  final BudgetService service;

  const ObjectifsScreen({super.key, required this.service});

  static Future<void> open(
    BuildContext context, {
    required BudgetService service,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ObjectifsScreen(service: service),
      ),
    );
  }

  @override
  State<ObjectifsScreen> createState() => _ObjectifsScreenState();
}

class _ObjectifsScreenState extends State<ObjectifsScreen> {
  String _filter = 'tous';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final all = widget.service.objectifs;
        final filtered = all.where((o) {
          switch (_filter) {
            case 'en_cours':
              return !o.estAtteint;
            case 'atteints':
              return o.estAtteint;
            case 'foyer':
              return o.estPartageFoyer;
            default:
              return true;
          }
        }).toList();

        final totalSaved = widget.service.totalEpargneObjectifs;
        final totalTarget = widget.service.totalCibleObjectifs;
        final globalRatio = totalTarget > 0
            ? (totalSaved / totalTarget).clamp(0.0, 1.0)
            : 0.0;
        final active = widget.service.moisActif;
        final monthlySurplus =
            widget.service.calculerSoldeRestant(active.mois, active.annee);

        return Scaffold(
          backgroundColor: MasroufiColors.canvas,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            title: const Text(
              'Mes Objectifs & Projets',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: MasroufiColors.ink,
              ),
            ),
            actions: [
              TextButton.icon(
                key: const Key('objectifs_add_appbar_button'),
                onPressed: () =>
                    ObjectifModalSheet.show(context, service: widget.service),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Nouveau',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
            children: [
              // Summary Hero
              ZelligeHeroBackground(
                isAlert: false,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'TOTAL ÉPARGNÉ SUR OBJECTIFS',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${(globalRatio * 100).round()}%',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        MasroufiFormatters.formatMAD(totalSaved),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Objectif cumulé : ${MasroufiFormatters.formatMAD(totalTarget)} • ${all.length} projets',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: globalRatio,
                          minHeight: 7,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF6EE7B7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Filter chips
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _FilterChipBtn(
                    label: 'Tous (${all.length})',
                    active: _filter == 'tous',
                    onTap: () => setState(() => _filter = 'tous'),
                  ),
                  _FilterChipBtn(
                    label: 'En cours',
                    active: _filter == 'en_cours',
                    onTap: () => setState(() => _filter = 'en_cours'),
                  ),
                  _FilterChipBtn(
                    label: 'Atteints',
                    active: _filter == 'atteints',
                    onTap: () => setState(() => _filter = 'atteints'),
                  ),
                  if (widget.service.currentFoyer != null)
                    _FilterChipBtn(
                      label: 'Foyer partagé',
                      active: _filter == 'foyer',
                      onTap: () => setState(() => _filter = 'foyer'),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              if (filtered.isEmpty)
                Container(
                  decoration: MasroufiTheme.m3CardDecoration(),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.flag_rounded,
                        size: 34,
                        color: MasroufiColors.emeraldMa,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Aucun objectif dans cette vue',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: MasroufiColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Créez un objectif pour un voyage, une voiture, un achat ou votre épargne.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: MasroufiColors.muted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () => ObjectifModalSheet.show(
                          context,
                          service: widget.service,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 17),
                        label: const Text('Créer un objectif'),
                        style: FilledButton.styleFrom(
                          backgroundColor: MasroufiColors.emeraldMa,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...filtered.map((obj) => _ObjectifDetailCard(
                      objectif: obj,
                      monthlySurplus: monthlySurplus,
                      onContribute: () => ContributeObjectifSheet.show(
                        context,
                        service: widget.service,
                        objectif: obj,
                      ),
                      onEdit: () => ObjectifModalSheet.show(
                        context,
                        service: widget.service,
                        existing: obj,
                      ),
                      onDelete: () {
                        widget.service.supprimerObjectif(obj.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text('Objectif « ${obj.titre} » supprimé'),
                          ),
                        );
                      },
                    )),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChipBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterChipBtn({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? MasroufiColors.emeraldMa : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active
                ? MasroufiColors.emeraldMa
                : MasroufiColors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : MasroufiColors.ink,
          ),
        ),
      ),
    );
  }
}

class _ObjectifDetailCard extends StatelessWidget {
  final ObjectifFinancier objectif;
  final double monthlySurplus;
  final VoidCallback onContribute;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ObjectifDetailCard({
    required this.objectif,
    required this.monthlySurplus,
    required this.onContribute,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final accent = MasroufiFormatters.parseHexColor(objectif.couleurHex);
    final monthsNeeded = (monthlySurplus > 0 && !objectif.estAtteint)
        ? (objectif.montantRestant / monthlySurplus).ceil()
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: MasroufiTheme.m3CardDecoration(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  MasroufiIcons.fromCode(objectif.iconeCode),
                  size: 20,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      objectif.titre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _Badge(
                          text: ObjectifFinancier.labelForType(objectif.type),
                          bg: accent.withValues(alpha: 0.12),
                          fg: accent,
                        ),
                        if (objectif.estPartageFoyer)
                          const _Badge(
                            text: 'Foyer partagé',
                            bg: MasroufiColors.emeraldSoft,
                            fg: MasroufiColors.emeraldMa,
                          ),
                        if (objectif.estAtteint)
                          const _Badge(
                            text: 'Atteint',
                            bg: MasroufiColors.emeraldSoft,
                            fg: MasroufiColors.emeraldMa,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded,
                    size: 17, color: MasroufiColors.muted),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded,
                    size: 17, color: MasroufiColors.muted),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: MasroufiColors.muted,
                    ),
                    children: [
                      TextSpan(
                        text: MasroufiFormatters.formatMAD(
                            objectif.montantActuel),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: MasroufiColors.ink,
                        ),
                      ),
                      TextSpan(
                        text:
                            ' / ${MasroufiFormatters.formatMAD(objectif.montantCible)}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${objectif.pourcentage}%',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: objectif.progression,
              minHeight: 8,
              backgroundColor: Colors.grey.shade100,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  objectif.estAtteint
                      ? 'Félicitations ! Objectif financé.'
                      : monthsNeeded != null
                          ? 'Reste ${MasroufiFormatters.formatMAD(objectif.montantRestant)} • ~$monthsNeeded mois au rythme actuel'
                          : 'Reste ${MasroufiFormatters.formatMAD(objectif.montantRestant)} • Échéance ${MasroufiFormatters.formatMonthYear(objectif.dateEcheance.month, objectif.dateEcheance.year)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: MasroufiColors.muted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                key: Key('contribute_objectif_${objectif.id}'),
                onPressed: onContribute,
                icon: const Icon(Icons.add_rounded, size: 15),
                label: const Text(
                  'Verser',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: MasroufiColors.emeraldSoft,
                  foregroundColor: MasroufiColors.emeraldMa,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
              ),
            ],
          ),
          if (objectif.contributions.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: MasroufiColors.borderSubtle),
            const SizedBox(height: 8),
            ...objectif.contributions.take(2).map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.arrow_upward_rounded,
                            size: 13, color: MasroufiColors.emeraldMa),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${c.auteurNom} • ${c.note ?? 'Versement'} (${MasroufiFormatters.formatShortDate(c.date)})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: MasroufiColors.muted,
                            ),
                          ),
                        ),
                        Text(
                          '+${MasroufiFormatters.formatMAD(c.montant)}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: MasroufiColors.emeraldMa,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const _Badge({
    required this.text,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
