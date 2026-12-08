import 'package:flutter/material.dart';
import '../models/models.dart';
import '../screens/admin_screen.dart';
import '../services/budget_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';

/// Bottom sheet Profil, Couple / Foyer commun, et accès Console Admin.
class AccountFoyerSheet extends StatefulWidget {
  final BudgetService service;

  const AccountFoyerSheet({super.key, required this.service});

  static Future<void> show(
    BuildContext context, {
    required BudgetService service,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AccountFoyerSheet(service: service),
    );
  }

  @override
  State<AccountFoyerSheet> createState() => _AccountFoyerSheetState();
}

class _AccountFoyerSheetState extends State<AccountFoyerSheet> {
  final _partnerInputCtrl = TextEditingController();
  final _foyerNameCtrl = TextEditingController();

  @override
  void dispose() {
    _partnerInputCtrl.dispose();
    _foyerNameCtrl.dispose();
    super.dispose();
  }

  void _combineWithPartner(String identifier) {
    final messenger = ScaffoldMessenger.of(context);
    final foyer = widget.service.rejoindreFoyerParIdentifiant(
      identifier,
      nomFoyer: _foyerNameCtrl.text,
    );
    if (foyer != null) {
      _partnerInputCtrl.clear();
      _foyerNameCtrl.clear();
      messenger.showSnackBar(
        SnackBar(content: Text('Foyer créé : ${foyer.nom}')),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Utilisateur introuvable ou impossible à associer.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final user = widget.service.currentUser;
        final foyer = widget.service.currentFoyer;
        final partner = widget.service.partnerUser;
        final active = widget.service.moisActif;
        final breakdown =
            widget.service.getPartnerBreakdown(active.mois, active.annee);
        final availablePartners = widget.service.utilisateursStandard
            .where((u) => u.id != user.id && u.actif)
            .toList();
        final avatarColor =
            MasroufiFormatters.parseHexColor(user.avatarColorHex);

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88,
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
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: avatarColor,
                      child: Text(
                        user.initiales,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.nom,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: MasroufiColors.ink,
                            ),
                          ),
                          Text(
                            '${user.email} • ${user.isAdmin ? 'Admin' : 'Compte personnel'}',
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
                      if (user.isAdmin) ...[
                        FilledButton.icon(
                          key: const Key('open_admin_console_button'),
                          onPressed: () {
                            Navigator.of(context).pop();
                            AdminScreen.open(context, service: widget.service);
                          },
                          icon: const Icon(Icons.admin_panel_settings_rounded,
                              size: 18),
                          label: const Text(
                            'Ouvrir la Console Administrateur',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: MasroufiColors.ink,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // Section Couple / Foyer (Maison à deux)
                      if (!user.isAdmin)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: MasroufiColors.canvas,
                            borderRadius: BorderRadius.circular(18),
                            border:
                                Border.all(color: MasroufiColors.borderSubtle),
                          ),
                          child: foyer != null && partner != null
                              ? _ActiveCoupleView(
                                  foyer: foyer,
                                  user: user,
                                  partner: partner,
                                  mode: widget.service.coupleViewMode,
                                  breakdown: breakdown,
                                  onChangeMode: widget.service.setCoupleViewMode,
                                  onDissociate: () {
                                    widget.service.dissocierCouple(foyer.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Foyer dissocié'),
                                      ),
                                    );
                                  },
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            color: MasroufiColors.emeraldSoft,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: const Icon(
                                            Icons.home_rounded,
                                            size: 18,
                                            color: MasroufiColors.emeraldMa,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        const Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Couple / Foyer commun',
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: MasroufiColors.ink,
                                                ),
                                              ),
                                              Text(
                                                'Combinez deux comptes sous un même toit',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: MasroufiColors.muted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: MasroufiColors.borderSubtle,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Expanded(
                                            child: Text(
                                              'Votre code d\'invitation',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: MasroufiColors.muted,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'MAS-${user.id.toUpperCase()}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: MasroufiColors.emeraldMa,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    TextField(
                                      key: const Key('couple_partner_input'),
                                      controller: _partnerInputCtrl,
                                      style: const TextStyle(fontSize: 12.5),
                                      decoration: InputDecoration(
                                        hintText:
                                            'Email ou code du partenaire (ex: salma@masroufi.ma)',
                                        filled: true,
                                        fillColor: Colors.white,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 10),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                            color: MasroufiColors.borderSubtle,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _foyerNameCtrl,
                                      style: const TextStyle(fontSize: 12.5),
                                      decoration: InputDecoration(
                                        hintText:
                                            'Nom du foyer (ex: Maison Amine & Salma)',
                                        filled: true,
                                        fillColor: Colors.white,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 10),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                            color: MasroufiColors.borderSubtle,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    FilledButton.icon(
                                      key: const Key('combine_couple_button'),
                                      onPressed: () => _combineWithPartner(
                                          _partnerInputCtrl.text),
                                      icon: const Icon(
                                          Icons.favorite_rounded,
                                          size: 16),
                                      label: const Text(
                                        'Combiner les deux comptes',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            MasroufiColors.emeraldMa,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Ou choisir un partenaire disponible :',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: MasroufiColors.muted,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: availablePartners.map((p) {
                                        return ActionChip(
                                          key: Key('pair_with_${p.id}'),
                                          avatar: CircleAvatar(
                                            backgroundColor:
                                                MasroufiFormatters.parseHexColor(
                                                    p.avatarColorHex),
                                            child: Text(
                                              p.initiales,
                                              style: const TextStyle(
                                                fontSize: 8.5,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          label: Text(
                                            p.nom.split(' ').first,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          onPressed: () =>
                                              _combineWithPartner(p.id),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                        ),

                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        key: const Key('logout_button'),
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.service.logout();
                        },
                        icon: const Icon(Icons.logout_rounded, size: 17),
                        label: const Text(
                          'Se déconnecter / Changer d\'utilisateur',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: MasroufiColors.terracotta,
                          side: BorderSide(
                            color: MasroufiColors.terracotta
                                .withValues(alpha: 0.4),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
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

class _ActiveCoupleView extends StatelessWidget {
  final CoupleFoyer foyer;
  final UserAccount user;
  final UserAccount partner;
  final CoupleViewMode mode;
  final List<PartnerBudgetSummary> breakdown;
  final ValueChanged<CoupleViewMode> onChangeMode;
  final VoidCallback onDissociate;

  const _ActiveCoupleView({
    required this.foyer,
    required this.user,
    required this.partner,
    required this.mode,
    required this.breakdown,
    required this.onChangeMode,
    required this.onDissociate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
              child: const Icon(
                Icons.home_rounded,
                size: 18,
                color: MasroufiColors.emeraldMa,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    foyer.nom,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: MasroufiColors.ink,
                    ),
                  ),
                  Text(
                    '${user.nom.split(' ').first} & ${partner.nom.split(' ').first}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: MasroufiColors.emeraldMa,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: MasroufiColors.borderSubtle),
          ),
          child: Row(
            children: [
              Expanded(
                child: _ModeBtn(
                  label: 'Foyer combiné',
                  active: mode == CoupleViewMode.FOYER_COMBINE,
                  onTap: () => onChangeMode(CoupleViewMode.FOYER_COMBINE),
                ),
              ),
              Expanded(
                child: _ModeBtn(
                  label: 'Mon budget seul',
                  active: mode == CoupleViewMode.PERSONNEL,
                  onTap: () => onChangeMode(CoupleViewMode.PERSONNEL),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...breakdown.map((b) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: MasroufiColors.borderSubtle),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: MasroufiFormatters.parseHexColor(
                      b.user.avatarColorHex,
                    ),
                    child: Text(
                      b.user.initiales,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      b.user.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '+${MasroufiFormatters.formatMAD(b.revenus)}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: MasroufiColors.emeraldMa,
                        ),
                      ),
                      Text(
                        '-${MasroufiFormatters.formatMAD(b.depenses)}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: MasroufiColors.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )),
        const SizedBox(height: 4),
        TextButton.icon(
          key: const Key('dissociate_couple_button'),
          onPressed: onDissociate,
          icon: const Icon(Icons.link_off_rounded, size: 16),
          label: const Text(
            'Dissocier le foyer',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          style: TextButton.styleFrom(
            foregroundColor: MasroufiColors.terracotta,
          ),
        ),
      ],
    );
  }
}

class _ModeBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ModeBtn({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: active ? MasroufiColors.emeraldSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: active ? MasroufiColors.emeraldMa : MasroufiColors.muted,
          ),
        ),
      ),
    );
  }
}
