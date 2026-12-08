import 'enums.dart';

/// Compte utilisateur Masroufi (Admin ou Utilisateur standard).
class UserAccount {
  final String id;
  String nom;
  String email;
  String motDePasse;
  UserRole role;
  bool actif;
  String avatarColorHex;
  String? foyerId;

  UserAccount({
    required this.id,
    required this.nom,
    required this.email,
    required this.motDePasse,
    this.role = UserRole.USER,
    this.actif = true,
    this.avatarColorHex = '#0D6E52',
    this.foyerId,
  });

  bool get isAdmin => role == UserRole.ADMIN;

  String get initiales {
    final parts = nom.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserAccount copyWith({
    String? id,
    String? nom,
    String? email,
    String? motDePasse,
    UserRole? role,
    bool? actif,
    String? avatarColorHex,
    String? foyerId,
    bool clearFoyer = false,
  }) {
    return UserAccount(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      motDePasse: motDePasse ?? this.motDePasse,
      role: role ?? this.role,
      actif: actif ?? this.actif,
      avatarColorHex: avatarColorHex ?? this.avatarColorHex,
      foyerId: clearFoyer ? null : (foyerId ?? this.foyerId),
    );
  }
}
