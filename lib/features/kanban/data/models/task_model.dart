/// ===========================================================
/// TaskModel — Modelo de una Tarea
/// ===========================================================
/// Representa una tarjeta dentro de una columna del Kanban.
///
/// ¿Por qué tiene tanto `boardId` como `columnId`?
///   - boardId: para hacer query "todas las tareas de este tablero"
///   - columnId: para saber EN QUÉ COLUMNA está la tarea
///
///   Cuando arrastras una tarea de "To Do" a "Done":
///   → Solo actualizas `columnId` y `position`
///   → El documento NO se mueve, solo cambia un campo

class TaskModel {
  final String id; // ID único de la tarea
  final String boardId; // ¿A qué tablero pertenece?
  final String columnId; // ¿En qué columna está actualmente?
  final String title; // Título de la tarea
  final String description; // Descripción detallada
  final int position; // Orden vertical dentro de la columna

  TaskModel({
    required this.id,
    required this.boardId,
    required this.columnId,
    required this.title,
    required this.description,
    required this.position,
  });

  /// Firestore → Dart
  factory TaskModel.fromMap(Map<String, dynamic> map, String docId) {
    return TaskModel(
      id: docId,
      boardId: map['boardId'] ?? '',
      columnId: map['columnId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      position: map['position'] ?? 0,
    );
  }

  /// Dart → Firestore
  Map<String, dynamic> toMap() {
    return {
      'boardId': boardId,
      'columnId': columnId,
      'title': title,
      'description': description,
      'position': position,
    };
  }

  /// Crea una copia con campos modificados
  /// Esto es CLAVE para el drag & drop:
  ///   task.copyWith(columnId: 'nuevo_id', position: 2)
  /// Crea una nueva tarea con la nueva columna y posición
  /// sin mutar el objeto original (Riverpod detecta el cambio)
  TaskModel copyWith({
    String? columnId,
    String? title,
    String? description,
    int? position,
  }) {
    return TaskModel(
      id: id,
      boardId: boardId,
      columnId: columnId ?? this.columnId,
      title: title ?? this.title,
      description: description ?? this.description,
      position: position ?? this.position,
    );
  }
}
