import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/budget_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';

/// Bottom sheet affichant les `Alerte` générées par `BudgetService.verifierAlertes`
/// ainsi que les contrôles de démonstration (Alerte Dépassement & Réinitialisation).
class AlertsSheet extends StatelessWidget {
  final BudgetService service;

  const AlertsSheet({super.key, required this.service});

  static Future<void> show(
    BuildContext context, {
    required BudgetService service,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AlertsSheet(service: service),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final active = service.moisActif;
        final alertes = service.verifierAlertes(active.mois, active.annee);
        final monthLabel =
            MasroufiFormatters.formatMonthYear(active.mois, active.annee);

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.78,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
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
                            'Alertes & Contrôles Démo',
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
                      // Demo Over-budget Toggle & Reset
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: MasroufiColors.canvas,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: MasroufiColors.borderSubtle,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Alerte Dépassement (Démo)',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: MasroufiColors.ink,
                                        ),
                                      ),
                                      Text(
                                        'Simule une dépense urgente dépassant le revenu',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: MasroufiColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: service.demoOverBudget,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: MasroufiColors.terracotta,
                                  onChanged: (v) {
                                    service.setDemoOverBudget(v);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          v
                                              ? 'Simulation dépassement activée'
                                              : 'Simulation dépassement désactivée',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  service.resetDemoData();
                                  Navigator.of(context).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Données de démo réinitialisées',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.restart_alt_rounded,
                                    size: 16),
                                label: const Text(
                                  'Réinitialiser les données de démo',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: MasroufiColors.ink,
                                  side: const BorderSide(
                                      color: MasroufiColors.borderSubtle),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Alertes détectées (${alertes.length})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: MasroufiColors.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (alertes.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: MasroufiColors.emeraldSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.check_circle_rounded,
                                  color: MasroufiColors.emeraldMa, size: 20),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Aucun dépassement détecté pour ce mois.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: MasroufiColors.emeraldMa,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...alertes.map((a) {
                          final isRev = a.type == TypeAlerte.DEPASSEMENT_REVENU;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => service.marquerAlerteLue(
                                a,
                                active.mois,
                                active.annee,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isRev
                                      ? MasroufiColors.terracottaSoft
                                      : MasroufiColors.amberSoft,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: (isRev
                                            ? MasroufiColors.terracotta
                                            : MasroufiColors.amberMa)
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isRev
                                          ? Icons.warning_amber_rounded
                                          : Icons.notifications_active_rounded,
                                      size: 20,
                                      color: isRev
                                          ? MasroufiColors.terracotta
                                          : MasroufiColors.amberMa,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            a.message,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: a.estLue
                                                  ? FontWeight.w500
                                                  : FontWeight.w700,
                                              color: MasroufiColors.ink,
                                            ),
                                          ),
                                          Text(
                                            a.estLue
                                                ? 'Marquée comme lue'
                                                : 'Toucher pour marquer comme lue',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: MasroufiColors.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
