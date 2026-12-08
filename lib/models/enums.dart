// ignore_for_file: constant_identifier_names

/// Types de revenu selon le diagramme de classes UML de Masroufi.
enum TypeRevenu {
  FIXE,
  PONCTUEL,
}

/// Types d'alerte de dépassement budgétaire selon le diagramme UML.
enum TypeAlerte {
  DEPASSEMENT_REVENU,
  DEPASSEMENT_PLAFOND,
}

/// Rôle d'authentification d'un compte Masroufi.
enum UserRole {
  ADMIN,
  USER,
}

/// Mode d'affichage du budget lorsqu'un utilisateur est en couple/foyer.
enum CoupleViewMode {
  FOYER_COMBINE,
  PERSONNEL,
}

/// Catégorie d'un objectif financier (voyage, voiture, achat, etc.).
enum TypeObjectif {
  VOYAGE,
  VOITURE,
  MAISON,
  ACHAT,
  MARIAGE,
  ETUDES,
  EPARGNE,
  AUTRE,
}
