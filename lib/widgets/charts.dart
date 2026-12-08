import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';

class CategoryChartEntry {
  final String label;
  final double value;
  final Color color;

  const CategoryChartEntry({
    required this.label,
    required this.value,
    required this.color,
  });
}

/// Anneau de progression pour le Taux d'épargne (%).
class SavingsRingWidget extends StatelessWidget {
  final double rate;
  final bool isPositive;

  const SavingsRingWidget({
    super.key,
    required this.rate,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = rate.clamp(0.0, 100.0);
    final activeColor =
        isPositive ? MasroufiColors.emeraldMa : MasroufiColors.terracotta;
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(80, 80),
            painter: _RingPainter(
              progress: clamped / 100.0,
              activeColor: activeColor,
            ),
          ),
          Text(
            '${rate.round()}%',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: activeColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color activeColor;

  _RingPainter({required this.progress, required this.activeColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 10) / 2;

    final trackPaint = Paint()
      ..color = MasroufiColors.borderSubtle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawCircle(center, radius, trackPaint);

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor;
}

/// Graphique Camembert (Donut) des dépenses par catégorie avec sélection tactile.
class CategoryDoughnutChart extends StatefulWidget {
  final List<CategoryChartEntry> entries;

  const CategoryDoughnutChart({super.key, required this.entries});

  @override
  State<CategoryDoughnutChart> createState() => _CategoryDoughnutChartState();
}

class _CategoryDoughnutChartState extends State<CategoryDoughnutChart> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.entries.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Text(
            'Aucune dépense ce mois-ci',
            style: TextStyle(color: MasroufiColors.muted, fontSize: 12),
          ),
        ),
      );
    }

    final total = widget.entries.fold<double>(0, (s, e) => s + e.value);
    final selected = (_selectedIndex != null &&
            _selectedIndex! < widget.entries.length)
        ? widget.entries[_selectedIndex!]
        : null;

    return Column(
      children: [
        SizedBox(
          height: 185,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(180, 180),
                painter: _DoughnutPainter(
                  entries: widget.entries,
                  total: total,
                  selectedIndex: _selectedIndex,
                ),
              ),
              SizedBox(
                width: 106,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selected != null ? selected.label : 'Total',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: MasroufiColors.muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        MasroufiFormatters.formatMAD(
                          selected != null ? selected.value : total,
                        ),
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
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: List.generate(widget.entries.length, (i) {
            final item = widget.entries[i];
            final isSelected = _selectedIndex == i;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedIndex = isSelected ? null : i;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? item.color.withValues(alpha: 0.14)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: item.color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: MasroufiColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _DoughnutPainter extends CustomPainter {
  final List<CategoryChartEntry> entries;
  final double total;
  final int? selectedIndex;

  _DoughnutPainter({
    required this.entries,
    required this.total,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = min(size.width, size.height) / 2 - 10;
    double startAngle = -pi / 2;

    for (int i = 0; i < entries.length; i++) {
      final sweep = (entries[i].value / total) * 2 * pi;
      final isSelected = selectedIndex == i;
      final strokeW = isSelected ? 28.0 : 23.0;
      final paint = Paint()
        ..color = entries[i].color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: baseRadius),
        startAngle,
        max(0.02, sweep - 0.025),
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DoughnutPainter oldDelegate) =>
      oldDelegate.entries != entries ||
      oldDelegate.total != total ||
      oldDelegate.selectedIndex != selectedIndex;
}

/// Graphique en barres des dépenses par catégorie.
class CategoryBarChart extends StatelessWidget {
  final List<CategoryChartEntry> entries;

  const CategoryBarChart({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Text(
            'Aucune dépense ce mois-ci',
            style: TextStyle(color: MasroufiColors.muted, fontSize: 12),
          ),
        ),
      );
    }

    final maxVal = entries.fold<double>(0, (m, e) => max(m, e.value));
    final displayed = entries.take(8).toList();

    return SizedBox(
      height: 210,
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: displayed.map((e) {
                final ratio = maxVal > 0 ? (e.value / maxVal).clamp(0.05, 1.0) : 0.0;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${e.value.round()}',
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: MasroufiColors.muted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: ratio,
                              widthFactor: 0.72,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: e.color,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: displayed.map((e) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Text(
                    e.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: MasroufiColors.muted,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// Graphique groupé comparant Mois A vs Mois B (Revenus, Dépenses, Solde).
class MonthCompareBarChart extends StatelessWidget {
  final String labelA;
  final String labelB;
  final double revA;
  final double depA;
  final double soldeA;
  final double revB;
  final double depB;
  final double soldeB;

  const MonthCompareBarChart({
    super.key,
    required this.labelA,
    required this.labelB,
    required this.revA,
    required this.depA,
    required this.soldeA,
    required this.revB,
    required this.depB,
    required this.soldeB,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = [
      revA.abs(),
      depA.abs(),
      soldeA.abs(),
      revB.abs(),
      depB.abs(),
      soldeB.abs(),
      1000.0,
    ].reduce(max);

    return Column(
      children: [
        SizedBox(
          height: 175,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _CompareGroup(
                title: 'Revenus',
                valA: revA,
                valB: revB,
                maxVal: maxVal,
              ),
              _CompareGroup(
                title: 'Dépenses',
                valA: depA,
                valB: depB,
                maxVal: maxVal,
              ),
              _CompareGroup(
                title: 'Solde',
                valA: soldeA,
                valB: soldeB,
                maxVal: maxVal,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 6,
          children: [
            _LegendDot(color: MasroufiColors.emeraldMa, label: labelA),
            _LegendDot(color: MasroufiColors.amberMa, label: labelB),
          ],
        ),
      ],
    );
  }
}

class _CompareGroup extends StatelessWidget {
  final String title;
  final double valA;
  final double valB;
  final double maxVal;

  const _CompareGroup({
    required this.title,
    required this.valA,
    required this.valB,
    required this.maxVal,
  });

  @override
  Widget build(BuildContext context) {
    final factorA = (valA.abs() / maxVal).clamp(0.04, 1.0);
    final factorB = (valB.abs() / maxVal).clamp(0.04, 1.0);

    return Expanded(
      child: Column(
        children: [
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _SingleCompareBar(
                    value: valA,
                    heightFactor: factorA,
                    color: MasroufiColors.emeraldMa,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _SingleCompareBar(
                    value: valB,
                    heightFactor: factorB,
                    color: MasroufiColors.amberMa,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: MasroufiColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _SingleCompareBar extends StatelessWidget {
  final double value;
  final double heightFactor;
  final Color color;

  const _SingleCompareBar({
    required this.value,
    required this.heightFactor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${value.round()}',
            maxLines: 1,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color:
                  value < 0 ? MasroufiColors.terracotta : MasroufiColors.muted,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: heightFactor,
              child: Container(
                width: 20,
                decoration: BoxDecoration(
                  color: value < 0 ? MasroufiColors.terracotta : color,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: MasroufiColors.ink,
          ),
        ),
      ],
    );
  }
}
