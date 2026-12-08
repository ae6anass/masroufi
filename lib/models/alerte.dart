import 'enums.dart';

/// Modèle Alerte conforme au diagramme de classes UML.
class Alerte {
  final int id;
  TypeAlerte type;
  String message;
  DateTime dateCreation;
  bool estLue;

  Alerte({
    required this.id,
    required this.type,
    required this.message,
    required this.dateCreation,
    this.estLue = false,
  });

  Alerte copyWith({
    int? id,
    TypeAlerte? type,
    String? message,
    DateTime? dateCreation,
    bool? estLue,
  }) {
    return Alerte(
      id: id ?? this.id,
      type: type ?? this.type,
      message: message ?? this.message,
      dateCreation: dateCreation ?? this.dateCreation,
      estLue: estLue ?? this.estLue,
    );
  }
}
