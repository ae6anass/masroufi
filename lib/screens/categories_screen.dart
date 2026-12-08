import 'package:flutter/material.dart';
import '../services/budget_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_mapper.dart';
import '../widgets/category_modal_sheet.dart';

/// Écran 2 : Catégories & Dépenses (Courantes vs Provisions).
class CategoriesScreen extends StatefulWidget {
  final BudgetService service;

  const CategoriesScreen({super.key, required this.service});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  bool _showProvisions = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.service.moisActif;
    final spendingMap =
        widget.service.getDepensesParCategorie(active.mois, active.annee);
    final filteredCats = widget.service.categories
        .where((c) => c.estProvision == _showProvisions)
        .toList();

    final totalSpent = filteredCats.fold<double>(
      0,
      (sum, c) => sum + (spendingMap[c.id] ?? 0),
    );
    final totalLimit = filteredCats.fold<double>(
      0,
      (sum, c) => sum + (c.plafondMensuel ?? 0),
    );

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
                    'Catégories',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: MasroufiColors.ink,
                    ),
                  ),
                  Text(
                    MasroufiFormatters.formatMonthYear(
                        active.mois, active.annee),
                    style: const TextStyle(
                      fontSize: 11,
                      color: MasroufiColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => CategoryModalSheet.show(
                context,
                service: widget.service,
                defaultEstProvision: _showProvisions,
              ),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text(
                'Nouvelle',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: MasroufiColors.emeraldMa,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 2-Tab Segmented Control
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFE7E5E4).withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: _SubTabBtn(
                  label: 'Courantes',
                  active: !_showProvisions,
                  onTap: () => setState(() => _showProvisions = false),
                ),
              ),
              Expanded(
                child: _SubTabBtn(
                  label: 'Provisions',
                  active: _showProvisions,
                  onTap: () => setState(() => _showProvisions = true),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Group Summary Strip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: MasroufiColors.emeraldSoft.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: MasroufiColors.emeraldMa.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _showProvisions
                          ? 'Provisions mensualisées'
                          : 'Dépenses courantes',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.emeraldMa,
                      ),
                    ),
                    const SizedBox(height: 2),
                    RichText(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: MasroufiColors.ink,
                        ),
                        children: [
                          TextSpan(
                              text: MasroufiFormatters.formatMAD(totalSpent)),
                          TextSpan(
                            text:
                                ' / ${MasroufiFormatters.formatMAD(totalLimit)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w400,
                              color: MasroufiColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${filteredCats.length} postes',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: MasroufiColors.emeraldMa,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Category Cards
        ...filteredCats.map((cat) {
          final spent = spendingMap[cat.id] ?? 0;
          final limit = cat.plafondMensuel ?? 0;
          final pct = limit > 0 ? ((spent / limit) * 100).round() : 0;
          final progress = (pct / 100).clamp(0.0, 1.0);

          Color accent = MasroufiColors.emeraldMa;
          Color softBg = MasroufiColors.emeraldSoft;
          if (pct > 100) {
            accent = MasroufiColors.terracotta;
            softBg = MasroufiColors.terracottaSoft;
          } else if (pct >= 80) {
            accent = MasroufiColors.amberMa;
            softBg = MasroufiColors.amberSoft;
          }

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
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: softBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          MasroufiIcons.fromCode(cat.iconeCode),
                          size: 18,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cat.nom,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: MasroufiColors.ink,
                              ),
                            ),
                            RichText(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: MasroufiColors.muted,
                                ),
                                children: [
                                  TextSpan(
                                    text: MasroufiFormatters.formatMAD(spent),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: MasroufiColors.ink,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' / ${MasroufiFormatters.formatMAD(limit)}',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: softBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$pct%',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        constraints: const BoxConstraints(
                            minWidth: 32, minHeight: 32),
                        padding: const EdgeInsets.all(6),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => CategoryModalSheet.show(
                          context,
                          service: widget.service,
                          existing: cat,
                        ),
                        icon: const Icon(Icons.edit_rounded,
                            size: 16, color: MasroufiColors.muted),
                        tooltip: 'Modifier ${cat.nom}',
                      ),
                      IconButton(
                        constraints: const BoxConstraints(
                            minWidth: 32, minHeight: 32),
                        padding: const EdgeInsets.all(6),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          final ok = widget.service.supprimerCategorie(cat.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Catégorie « ${cat.nom} » supprimée'
                                    : 'Au moins une catégorie doit rester active',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.delete_outline_rounded,
                            size: 16, color: MasroufiColors.muted),
                        tooltip: 'Supprimer ${cat.nom}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade100,
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 4),
        Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('add_category_bottom_button'),
            borderRadius: BorderRadius.circular(16),
            onTap: () => CategoryModalSheet.show(
              context,
              service: widget.service,
              defaultEstProvision: _showProvisions,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: MasroufiColors.emeraldSoft.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: MasroufiColors.emeraldMa.withValues(alpha: 0.35),
                  width: 1.2,
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_circle_outline_rounded,
                    size: 18,
                    color: MasroufiColors.emeraldMa,
                  ),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Ajouter une nouvelle catégorie',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.emeraldMa,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SubTabBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SubTabBtn({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? MasroufiColors.emeraldMa : MasroufiColors.muted,
          ),
        ),
      ),
    );
  }
}
