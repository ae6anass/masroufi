import 'package:flutter/material.dart';
import '../models/models.dart';
import '../screens/admin_screen.dart';
import '../screens/objectifs_screen.dart';
import '../services/budget_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_mapper.dart';
import '../widgets/account_foyer_sheet.dart';
import '../widgets/alerts_sheet.dart';
import '../widgets/income_modal_sheet.dart';
import '../widgets/objectif_modal_sheet.dart';
import '../widgets/quick_add_sheet.dart';
import '../widgets/zellige_pattern.dart';

/// Écran 1 : Accueil (Tableau de bord & Solde).
class AccueilScreen extends StatelessWidget {
  final BudgetService service;

  const AccueilScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final active = service.moisActif;
    final income = service.calculerRevenuTotal(active.mois, active.annee);
    final fixedIncome = service.calculerRevenuFixe(active.mois, active.annee);
    final bonusIncome = service.calculerRevenuPonctuel(active.mois, active.annee);
    final expenses = service.calculerDepensesTotales(active.mois, active.annee);
    final balance = service.calculerSoldeRestant(active.mois, active.annee);
    final savingsRate =
        service.calculerTauxEpargne(active.mois, active.annee).round();
    final isOverBudget = expenses > income;
    final alertes = service.verifierAlertes(active.mois, active.annee);
    final unreadCount = alertes.where((a) => !a.estLue).length;
    final expensesList = service.getDepensesDuMois(active.mois, active.annee);

    final monthIdx = service.moisDisponibles.indexOf(active);
    final hasPrev = monthIdx > 0;
    final hasNext =
        monthIdx >= 0 && monthIdx < service.moisDisponibles.length - 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        // Top Bar
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: MasroufiColors.emeraldMa,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: MasroufiColors.emeraldMa.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Masroufi',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: MasroufiColors.ink,
                      height: 1.0,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Budget « à la Marocaine »',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: MasroufiColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            // Alertes & Démo button
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => AlertsSheet.show(context, service: service),
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: alertes.isNotEmpty
                      ? MasroufiColors.terracottaSoft
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: MasroufiColors.ink.withValues(alpha: 0.08),
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      size: 18,
                      color: alertes.isNotEmpty
                          ? MasroufiColors.terracotta
                          : MasroufiColors.ink,
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        right: -3,
                        top: -3,
                        child: Container(
                          width: 14,
                          height: 14,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: MasroufiColors.terracotta,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            // Month Selector
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: MasroufiColors.ink.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MonthArrowBtn(
                    icon: Icons.chevron_left_rounded,
                    enabled: hasPrev,
                    onTap: service.precedentMois,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      MasroufiFormatters.formatMonthYear(
                          active.mois, active.annee),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                  ),
                  _MonthArrowBtn(
                    icon: Icons.chevron_right_rounded,
                    enabled: hasNext,
                    onTap: service.suivantMois,
                  ),
                ],
              ),
            ),
          ],
        ),

        // User / Couple Foyer / Admin Bar
        const SizedBox(height: 12),
        _UserFoyerStrip(service: service),

        // Conditional Over-Budget Alert Banner
        if (isOverBudget) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: MasroufiColors.terracotta,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: MasroufiColors.terracotta.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Alerte : Vos dépenses dépassent votre revenu mensuel',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else if (alertes.any((a) => a.type == TypeAlerte.DEPASSEMENT_PLAFOND)) ...[
          const SizedBox(height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => AlertsSheet.show(context, service: service),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: MasroufiColors.amberSoft,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: MasroufiColors.amberMa.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    color: MasroufiColors.amberMa,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      alertes
                          .firstWhere(
                              (a) => a.type == TypeAlerte.DEPASSEMENT_PLAFOND)
                          .message,
                      style: const TextStyle(
                        color: MasroufiColors.ink,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      size: 16, color: MasroufiColors.muted),
                ],
              ),
            ),
          ),
        ],

        const SizedBox(height: 16),

        // Hero Emerald Green Card with Zellige Pattern
        ZelligeHeroBackground(
          isAlert: isOverBudget,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'SOLDE RESTANT',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.9,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: isOverBudget
                            ? MasroufiColors.terracotta
                            : Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isOverBudget ? 'Déficit' : '$savingsRate% épargné',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  MasroufiFormatters.formatMAD(balance),
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: isOverBudget ? const Color(0xFFFECACA) : Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.only(top: 14),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _HeroStatBox(
                          icon: Icons.trending_up_rounded,
                          iconColor: const Color(0xFF6EE7B7),
                          label: 'Revenu Total',
                          value: MasroufiFormatters.formatMAD(income),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _HeroStatBox(
                          icon: Icons.trending_down_rounded,
                          iconColor: const Color(0xFFFCD34D),
                          label: 'Dépenses',
                          value: MasroufiFormatters.formatMAD(expenses),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Quick Gestion des Revenus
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
                          'Gestion des Revenus',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: MasroufiColors.ink,
                          ),
                        ),
                        Text(
                          'Fixe mensuel & primes ponctuelles',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: MasroufiColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () =>
                        IncomeModalSheet.show(context, service: service),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: MasroufiColors.emeraldSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit_rounded,
                              size: 13, color: MasroufiColors.emeraldMa),
                          SizedBox(width: 4),
                          Text(
                            'Gérer',
                            style: TextStyle(
                              fontSize: 12,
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
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: MasroufiColors.canvas,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: MasroufiColors.borderSubtle,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Revenu Fixe',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: MasroufiColors.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            MasroufiFormatters.formatMAD(fixedIncome),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: MasroufiColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: MasroufiColors.canvas,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: MasroufiColors.borderSubtle,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Primes (ponctuels)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: MasroufiColors.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            MasroufiFormatters.formatMAD(bonusIncome,
                                withSign: true),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: MasroufiColors.emeraldMa,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Dernières Dépenses (CRUD complet : toucher pour éditer ou supprimer)
        Container(
          decoration: MasroufiTheme.m3CardDecoration(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Dernières Dépenses',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${expensesList.length} opérations',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: MasroufiColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (expensesList.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Aucune dépense enregistrée pour ce mois.',
                    style: TextStyle(fontSize: 12, color: MasroufiColors.muted),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: expensesList.length.clamp(0, 8),
                  separatorBuilder: (_, _) => const Divider(
                    height: 1,
                    color: MasroufiColors.borderSubtle,
                  ),
                  itemBuilder: (context, idx) {
                    final exp = expensesList[idx];
                    final cat = service.getCategorieById(exp.categorieId);
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => QuickAddSheet.show(
                        context,
                        service: service,
                        existingDepense: exp,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: exp.isDemo
                                    ? MasroufiColors.terracottaSoft
                                    : MasroufiColors.emeraldSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                MasroufiIcons.fromCode(cat.iconeCode),
                                size: 18,
                                color: exp.isDemo
                                    ? MasroufiColors.terracotta
                                    : MasroufiColors.emeraldMa,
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
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: MasroufiColors.ink,
                                    ),
                                  ),
                                  Text(
                                    '${MasroufiFormatters.formatShortDate(exp.date)}${service.isCombinedCoupleView && (exp.auteurNom?.isNotEmpty ?? false) ? ' • ${exp.auteurNom}' : ''}${(exp.description?.isNotEmpty ?? false) ? ' • ${exp.description}' : ''}',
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
                            Text(
                              '-${MasroufiFormatters.formatMAD(exp.montant)}',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: exp.isDemo
                                    ? MasroufiColors.terracotta
                                    : MasroufiColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Mes Objectifs (Voyage, Voiture, Maison, Achats...)
        _ObjectifsSummaryCard(service: service),
      ],
    );
  }
}

class _MonthArrowBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _MonthArrowBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? MasroufiColors.ink : Colors.grey.shade300,
        ),
      ),
    );
  }
}

class _HeroStatBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _HeroStatBox({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: iconColor),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _UserFoyerStrip extends StatelessWidget {
  final BudgetService service;

  const _UserFoyerStrip({required this.service});

  @override
  Widget build(BuildContext context) {
    final user = service.currentUser;
    final foyer = service.currentFoyer;
    final partner = service.partnerUser;
    final isCombined = service.isCombinedCoupleView;
    final avatarColor = MasroufiFormatters.parseHexColor(user.avatarColorHex);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MasroufiColors.borderSubtle),
      ),
      child: Row(
        children: [
          InkWell(
            key: const Key('user_foyer_button'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => AccountFoyerSheet.show(context, service: service),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: avatarColor,
                  child: Text(
                    user.initiales,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (foyer != null && partner != null) ...[
                  Transform.translate(
                    offset: const Offset(-6, 0),
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: MasroufiFormatters.parseHexColor(
                          partner.avatarColorHex),
                      child: Text(
                        partner.initiales,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              onTap: () => AccountFoyerSheet.show(context, service: service),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    foyer != null
                        ? (isCombined ? foyer.nom : '${user.nom} (Perso)')
                        : user.nom,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: MasroufiColors.ink,
                    ),
                  ),
                  Text(
                    user.isAdmin
                        ? 'Administrateur'
                        : foyer != null
                            ? (isCombined
                                ? 'Budget couple combiné'
                                : 'Vue personnelle (${foyer.nom})')
                            : 'Compte perso • Associer un foyer',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: MasroufiColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          if (user.isAdmin)
            InkWell(
              key: const Key('top_admin_button'),
              borderRadius: BorderRadius.circular(10),
              onTap: () => AdminScreen.open(context, service: service),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: MasroufiColors.amberSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Admin',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: MasroufiColors.amberMa,
                  ),
                ),
              ),
            )
          else if (foyer != null)
            InkWell(
              key: const Key('toggle_foyer_mode_chip'),
              borderRadius: BorderRadius.circular(10),
              onTap: () => service.setCoupleViewMode(
                isCombined
                    ? CoupleViewMode.PERSONNEL
                    : CoupleViewMode.FOYER_COMBINE,
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: isCombined
                      ? MasroufiColors.emeraldSoft
                      : MasroufiColors.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isCombined
                        ? MasroufiColors.emeraldMa.withValues(alpha: 0.3)
                        : MasroufiColors.borderSubtle,
                  ),
                ),
                child: Text(
                  isCombined ? 'Foyer' : 'Perso',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isCombined
                        ? MasroufiColors.emeraldMa
                        : MasroufiColors.muted,
                  ),
                ),
              ),
            )
          else
            InkWell(
              key: const Key('open_foyer_chip'),
              borderRadius: BorderRadius.circular(10),
              onTap: () => AccountFoyerSheet.show(context, service: service),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: MasroufiColors.emeraldSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Foyer',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: MasroufiColors.emeraldMa,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ObjectifsSummaryCard extends StatelessWidget {
  final BudgetService service;

  const _ObjectifsSummaryCard({required this.service});

  @override
  Widget build(BuildContext context) {
    final objectifs = service.objectifs;
    final preview = objectifs.take(2).toList();

    return Container(
      key: const Key('accueil_objectifs_card'),
      decoration: MasroufiTheme.m3CardDecoration(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mes Objectifs',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    Text(
                      'Voyage, voiture, maison & projets',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: MasroufiColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                key: const Key('accueil_open_objectifs_button'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => ObjectifsScreen.open(context, service: service),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: MasroufiColors.emeraldSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.flag_rounded,
                          size: 13, color: MasroufiColors.emeraldMa),
                      const SizedBox(width: 4),
                      Text(
                        'Voir (${objectifs.length})',
                        style: const TextStyle(
                          fontSize: 11.5,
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
          const SizedBox(height: 12),
          if (preview.isEmpty)
            OutlinedButton.icon(
              onPressed: () =>
                  ObjectifModalSheet.show(context, service: service),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Créer mon premier objectif'),
            )
          else
            ...preview.map((obj) {
              final accent = MasroufiFormatters.parseHexColor(obj.couleurHex);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: MasroufiColors.canvas,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MasroufiColors.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            MasroufiIcons.fromCode(obj.iconeCode),
                            size: 16,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                obj.titre,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: MasroufiColors.ink,
                                ),
                              ),
                              Text(
                                '${MasroufiFormatters.formatMAD(obj.montantActuel)} / ${MasroufiFormatters.formatMAD(obj.montantCible)}',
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
                        const SizedBox(width: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => ContributeObjectifSheet.show(
                            context,
                            service: service,
                            objectif: obj,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: MasroufiColors.emeraldMa
                                    .withValues(alpha: 0.3),
                              ),
                            ),
                            child: const Text(
                              '+ Verser',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: MasroufiColors.emeraldMa,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: obj.progression,
                        minHeight: 6,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                  ],
                ),
              );
            }),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => ObjectifModalSheet.show(context, service: service),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: MasroufiColors.emeraldSoft.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline_rounded,
                        size: 15, color: MasroufiColors.emeraldMa),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Ajouter un objectif (Voyage, Voiture...)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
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
      ),
    );
  }
}
