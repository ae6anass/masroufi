import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/budget_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';
import '../widgets/zellige_pattern.dart';

/// Écran d'authentification (Connexion, Inscription et accès rapide Admin + 9 utilisateurs).
class AuthScreen extends StatefulWidget {
  final BudgetService service;

  const AuthScreen({super.key, required this.service});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController(text: 'amine@masroufi.ma');
  final _passwordCtrl = TextEditingController(text: '1234');

  bool _isRegister = false;
  bool _obscurePassword = true;
  String? _errorText;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _errorText = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_isRegister) {
      final created = widget.service.registerUser(
        nom: _nameCtrl.text,
        email: _emailCtrl.text,
        motDePasse: _passwordCtrl.text,
      );
      if (created == null) {
        setState(() {
          _errorText = 'Cet email est déjà utilisé ou invalide.';
        });
      }
      return;
    }

    final result = widget.service.login(
      _emailCtrl.text,
      _passwordCtrl.text,
    );
    if (!result.success) {
      setState(() => _errorText = result.errorMessage);
    }
  }

  void _quickLogin(UserAccount user) {
    setState(() => _errorText = null);
    final ok = widget.service.loginAsUser(user.id);
    if (!ok) {
      setState(() {
        _errorText = 'Ce compte est actuellement suspendu par l\'administrateur.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final users = widget.service.utilisateurs;
    final adminUsers = users.where((u) => u.isAdmin).toList();
    final standardUsers = users.where((u) => !u.isAdmin).toList();

    return Scaffold(
      backgroundColor: MasroufiColors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            ZelligeHeroBackground(
              isAlert: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Masroufi',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Budget « à la Marocaine » • Perso & Foyer',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.88),
                              fontWeight: FontWeight.w500,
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

            // Card Connexion / Inscription
            Container(
              decoration: MasroufiTheme.m3CardDecoration(),
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: MasroufiColors.canvas,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: MasroufiColors.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _AuthTabBtn(
                              label: 'Connexion',
                              active: !_isRegister,
                              onTap: () => setState(() {
                                _isRegister = false;
                                _errorText = null;
                              }),
                            ),
                          ),
                          Expanded(
                            child: _AuthTabBtn(
                              label: 'Créer un compte',
                              active: _isRegister,
                              onTap: () => setState(() {
                                _isRegister = true;
                                _errorText = null;
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_isRegister) ...[
                      const Text(
                        'Nom complet',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: MasroufiColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: const Key('auth_name_field'),
                        controller: _nameCtrl,
                        decoration: _inputDecoration('Ex : Sara El Amrani'),
                        validator: (v) => _isRegister &&
                                (v == null || v.trim().isEmpty)
                            ? 'Nom requis'
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    const Text(
                      'Email ou identifiant',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: const Key('auth_email_field'),
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration('ex : amine@masroufi.ma'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Identifiant requis'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Mot de passe',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: const Key('auth_password_field'),
                      controller: _passwordCtrl,
                      obscureText: _obscurePassword,
                      decoration: _inputDecoration('••••').copyWith(
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            size: 18,
                            color: MasroufiColors.muted,
                          ),
                        ),
                      ),
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Mot de passe requis'
                          : null,
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: MasroufiColors.terracottaSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 16,
                              color: MasroufiColors.terracotta,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorText!,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: MasroufiColors.terracotta,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('auth_submit_button'),
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: MasroufiColors.emeraldMa,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _isRegister ? 'Créer et accéder' : 'Se connecter',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Accès rapide Admin + 9 utilisateurs
            Container(
              decoration: MasroufiTheme.m3CardDecoration(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        size: 18,
                        color: MasroufiColors.emeraldMa,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Accès rapide (${adminUsers.length} Admin + ${standardUsers.length} Utilisateurs)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: MasroufiColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Touchez un profil pour vous connecter directement (mdp: admin123 pour Admin, 1234 pour utilisateurs)',
                    style: TextStyle(fontSize: 11, color: MasroufiColors.muted),
                  ),
                  const SizedBox(height: 12),
                  ...adminUsers.map(
                    (admin) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _QuickAccountTile(
                        key: Key('quick_login_${admin.id}'),
                        user: admin,
                        foyer: widget.service.getFoyerForUser(admin.id),
                        onTap: () => _quickLogin(admin),
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: MasroufiColors.borderSubtle),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: standardUsers.map((u) {
                      final foyer = widget.service.getFoyerForUser(u.id);
                      final color = MasroufiFormatters.parseHexColor(
                        u.avatarColorHex,
                      );
                      return InkWell(
                        key: Key('quick_login_${u.id}'),
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _quickLogin(u),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: u.actif
                                ? MasroufiColors.canvas
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: foyer != null
                                  ? MasroufiColors.emeraldMa
                                      .withValues(alpha: 0.35)
                                  : MasroufiColors.borderSubtle,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor:
                                    u.actif ? color : Colors.grey.shade400,
                                child: Text(
                                  u.initiales,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                u.nom.split(' ').first,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: u.actif
                                      ? MasroufiColors.ink
                                      : MasroufiColors.muted,
                                ),
                              ),
                              if (foyer != null) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.home_rounded,
                                  size: 13,
                                  color: MasroufiColors.emeraldMa,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: MasroufiColors.canvas,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: MasroufiColors.borderSubtle),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: MasroufiColors.borderSubtle),
      ),
    );
  }
}

class _AuthTabBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _AuthTabBtn({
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
          borderRadius: BorderRadius.circular(10),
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

class _QuickAccountTile extends StatelessWidget {
  final UserAccount user;
  final CoupleFoyer? foyer;
  final VoidCallback onTap;

  const _QuickAccountTile({
    super.key,
    required this.user,
    required this.foyer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: MasroufiColors.ink,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 16,
              backgroundColor: MasroufiColors.amberMa,
              child: Icon(
                Icons.admin_panel_settings_rounded,
                size: 18,
                color: Colors.white,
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
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${user.email} • Rôle Administrateur',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.login_rounded,
              size: 18,
              color: MasroufiColors.amberMa,
            ),
          ],
        ),
      ),
    );
  }
}
