/// Représente un foyer commun combinant deux utilisateurs (couple vivant sous le même toit).
class CoupleFoyer {
  final String id;
  String nom;
  final String user1Id;
  final String user2Id;
  final DateTime dateCreation;

  CoupleFoyer({
    required this.id,
    required this.nom,
    required this.user1Id,
    required this.user2Id,
    required this.dateCreation,
  });

  bool containsUser(String userId) => user1Id == userId || user2Id == userId;

  String? partnerOf(String userId) {
    if (user1Id == userId) return user2Id;
    if (user2Id == userId) return user1Id;
    return null;
  }

  CoupleFoyer copyWith({
    String? id,
    String? nom,
    String? user1Id,
    String? user2Id,
    DateTime? dateCreation,
  }) {
    return CoupleFoyer(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      user1Id: user1Id ?? this.user1Id,
      user2Id: user2Id ?? this.user2Id,
      dateCreation: dateCreation ?? this.dateCreation,
    );
  }
}
