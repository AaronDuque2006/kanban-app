/// ===========================================================
/// ColumnModel — Modelo de una Columna del Tablero
/// ===========================================================
/// Representa las columnas del Kanban: "To Do", "In Progress", "Done"
///
/// ¿Por qué `position`?
///   Firestore NO garantiza orden en los documentos.
///   Sin `position`, las columnas aparecerían en orden aleatorio.
///   Con `position`, usamos orderBy('position') para mostrarlas en orden.

class ColumnModel {
  final String id; // ID único de la columna
  final String boardId; // ¿A qué tablero pertenece?
  final String title; // "To Do", "In Progress", "Done"
  final int position; // Orden visual: 0, 1, 2...

  ColumnModel({
    required this.id,
    required this.boardId,
    required this.title,
    required this.position,
  });

  /// Firestore → Dart
  factory ColumnModel.fromMap(Map<String, dynamic> map, String docId) {
    return ColumnModel(
      id: docId,
      boardId: map['boardId'] ?? '',
      title: map['title'] ?? '',
      position: map['position'] ?? 0,
    );
  }

  /// Dart → Firestore
  Map<String, dynamic> toMap() {
    return {'boardId': boardId, 'title': title, 'position': position};
  }

  /// Crea una copia con campos modificados (patrón de inmutabilidad)
  /// Útil cuando necesitas cambiar solo el título o la posición
  ColumnModel copyWith({String? title, int? position}) {
    return ColumnModel(
      id: id,
      boardId: boardId,
      title: title ?? this.title,
      position: position ?? this.position,
    );
  }
}
