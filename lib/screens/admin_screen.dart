import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/budget_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';

/// Console Administrateur : gestion des comptes (Admin + utilisateurs) et des foyers/couples.
class AdminScreen extends StatelessWidget {
  final BudgetService service;

  const AdminScreen({super.key, required this.service});

  static Future<void> open(
    BuildContext context, {
    required BudgetService service,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdminScreen(service: service),
      ),
    );
  }

  Future<void> _showCreateUserDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController(text: '1234');
    final salaryCtrl = TextEditingController(text: '9500');
    UserRole role = UserRole.USER;
    final formKey = GlobalKey<FormState>();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text(
            'Nouveau compte utilisateur',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nom complet',
                      hintText: 'Ex : Mouad Benjelloun',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Nom requis' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      hintText: 'mouad@masroufi.ma',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Email requis'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: passCtrl,
                    decoration: const InputDecoration(labelText: 'Mot de passe'),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Requis' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: salaryCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Salaire mensuel initial (MAD)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<UserRole>(
                    initialValue: role,
                    decoration: const InputDecoration(labelText: 'Rôle'),
                    items: const [
                      DropdownMenuItem(
                        value: UserRole.USER,
                        child: Text('Utilisateur standard'),
                      ),
                      DropdownMenuItem(
                        value: UserRole.ADMIN,
                        child: Text('Administrateur'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setLocal(() => role = v);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final salary = double.tryParse(salaryCtrl.text.trim()) ?? 0;
                final user = service.adminCreateUser(
                  nom: nameCtrl.text,
                  email: emailCtrl.text,
                  motDePasse: passCtrl.text,
                  role: role,
                  salaireInitial: salary,
                );
                Navigator.of(ctx).pop(user != null);
              },
              style: FilledButton.styleFrom(
                backgroundColor: MasroufiColors.emeraldMa,
              ),
              child: const Text('Créer'),
            ),
          ],
        ),
      ),
    );

    nameCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    salaryCtrl.dispose();

    if (created == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nouveau compte créé avec succès')),
      );
    }
  }

  Future<void> _showCombineCoupleDialog(BuildContext context) async {
    final candidates = service.utilisateursStandard;
    if (candidates.length < 2) return;

    String u1 = candidates[0].id;
    String u2 = candidates[1].id;
    final foyerNameCtrl = TextEditingController();

    final combined = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text(
            'Combiner deux utilisateurs (Foyer)',
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Les deux comptes partageront un budget de foyer commun (revenus, dépenses et objectifs partagés).',
                  style: TextStyle(fontSize: 11.5, color: MasroufiColors.muted),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: u1,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Partenaire 1'),
                  items: candidates
                      .map((u) => DropdownMenuItem(
                            value: u.id,
                            child: Text(u.nom, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setLocal(() => u1 = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: u2,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Partenaire 2'),
                  items: candidates
                      .map((u) => DropdownMenuItem(
                            value: u.id,
                            child: Text(u.nom, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setLocal(() => u2 = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: foyerNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nom du foyer (optionnel)',
                    hintText: 'Ex : Maison Amine & Salma',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: u1 == u2
                  ? null
                  : () {
                      final foyer = service.combinerUtilisateursEnCouple(
                        u1,
                        u2,
                        nomFoyer: foyerNameCtrl.text,
                      );
                      Navigator.of(ctx).pop(foyer != null);
                    },
              style: FilledButton.styleFrom(
                backgroundColor: MasroufiColors.emeraldMa,
              ),
              child: const Text('Combiner'),
            ),
          ],
        ),
      ),
    );

    foyerNameCtrl.dispose();
    if (combined == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Couple / Foyer créé et combiné')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final users = service.utilisateurs;
        final activeCount = users.where((u) => u.actif).length;
        final foyers = service.foyers;

        return Scaffold(
          backgroundColor: MasroufiColors.canvas,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            title: const Text(
              'Console Administrateur',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: MasroufiColors.ink,
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: () => _showCreateUserDialog(context),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                label: const Text(
                  'Ajouter',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
            children: [
              // KPI Strip
              Row(
                children: [
                  Expanded(
                    child: _AdminStatCard(
                      label: 'Comptes',
                      value: '${users.length}',
                      color: MasroufiColors.emeraldMa,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _AdminStatCard(
                      label: 'Actifs',
                      value: '$activeCount',
                      color: const Color(0xFF3B82F6),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _AdminStatCard(
                      label: 'Couples',
                      value: '${foyers.length}',
                      color: MasroufiColors.amberMa,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Couples / Foyers Section
              Container(
                decoration: MasroufiTheme.m3CardDecoration(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Couples & Foyers communs',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: MasroufiColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonalIcon(
                          key: const Key('admin_combine_couple_btn'),
                          onPressed: () => _showCombineCoupleDialog(context),
                          icon: const Icon(Icons.link_rounded, size: 15),
                          label: const Text(
                            'Combiner',
                            style: TextStyle(
                                fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: MasroufiColors.emeraldSoft,
                            foregroundColor: MasroufiColors.emeraldMa,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (foyers.isEmpty)
                      const Text(
                        'Aucun foyer combiné pour le moment.',
                        style: TextStyle(
                            fontSize: 12, color: MasroufiColors.muted),
                      )
                    else
                      ...foyers.map((f) {
                        final u1 = service.getUserById(f.user1Id);
                        final u2 = service.getUserById(f.user2Id);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: MasroufiColors.emeraldSoft
                                .withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: MasroufiColors.emeraldMa
                                  .withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.home_rounded,
                                size: 20,
                                color: MasroufiColors.emeraldMa,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      f.nom,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: MasroufiColors.ink,
                                      ),
                                    ),
                                    Text(
                                      '${u1?.nom ?? ''} + ${u2?.nom ?? ''}',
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
                              TextButton(
                                onPressed: () => service.dissocierCouple(f.id),
                                child: const Text(
                                  'Dissocier',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: MasroufiColors.terracotta,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Utilisateurs list
              Text(
                'Utilisateurs (${users.length})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: MasroufiColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              ...users.map((user) {
                final stats = service.getUserStatsSummary(user.id);
                final rev = (stats['revenus'] as double);
                final dep = (stats['depenses'] as double);
                final objCount = (stats['objectifs'] as int);
                final foyer = service.getFoyerForUser(user.id);
                final isSelf = user.id == service.currentUser.id;
                final avatarColor =
                    MasroufiFormatters.parseHexColor(user.avatarColorHex);

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: MasroufiTheme.m3CardDecoration(),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 19,
                            backgroundColor:
                                user.actif ? avatarColor : Colors.grey.shade400,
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
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        user.nom,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: MasroufiColors.ink,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: user.isAdmin
                                            ? MasroufiColors.amberSoft
                                            : MasroufiColors.emeraldSoft,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        user.isAdmin ? 'Admin' : 'Utilisateur',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: user.isAdmin
                                              ? MasroufiColors.amberMa
                                              : MasroufiColors.emeraldMa,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  user.email,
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
                          if (!isSelf)
                            Switch(
                              value: user.actif,
                              activeThumbColor: Colors.white,
                              activeTrackColor: MasroufiColors.emeraldMa,
                              onChanged: (_) =>
                                  service.adminToggleUserActive(user.id),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _MiniChip(
                            label:
                                'Rev: ${MasroufiFormatters.formatMAD(rev)}',
                          ),
                          _MiniChip(
                            label:
                                'Dép: ${MasroufiFormatters.formatMAD(dep)}',
                          ),
                          _MiniChip(label: '$objCount objectifs'),
                          if (foyer != null)
                            _MiniChip(
                              label: foyer.nom,
                              highlight: true,
                            ),
                        ],
                      ),
                      if (!isSelf) ...[
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (user.actif)
                              TextButton.icon(
                                onPressed: () {
                                  service.loginAsUser(user.id);
                                  Navigator.of(context).pop();
                                },
                                icon: const Icon(Icons.login_rounded, size: 15),
                                label: const Text(
                                  'Ouvrir ce compte',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                            if (!user.isAdmin)
                              IconButton(
                                onPressed: () =>
                                    service.adminDeleteUser(user.id),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: MasroufiColors.terracotta,
                                ),
                                tooltip: 'Supprimer ${user.nom}',
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _AdminStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _AdminStatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: MasroufiTheme.m3CardDecoration(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: MasroufiColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final bool highlight;

  const _MiniChip({required this.label, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlight ? MasroufiColors.emeraldSoft : MasroufiColors.canvas,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: highlight
              ? MasroufiColors.emeraldMa.withValues(alpha: 0.25)
              : MasroufiColors.borderSubtle,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: highlight ? MasroufiColors.emeraldMa : MasroufiColors.ink,
        ),
      ),
    );
  }
}
