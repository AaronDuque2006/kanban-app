/// ===========================================================
/// BoardRepository — Repositorio del Tablero Kanban
/// ===========================================================
/// Este repositorio encapsula TODAS las operaciones de Firestore
/// para boards, columns y tasks.
///
/// ¿Por qué un solo repositorio y no uno por modelo?
///   Para un proyecto de este tamaño, un solo repositorio es más simple.
///   En proyectos grandes, podrías separar en BoardRepository,
///   ColumnRepository y TaskRepository.
///
/// Conceptos clave usados aquí:
///   - Future: operación que se hace UNA vez (crear, actualizar, borrar)
///   - Stream: flujo continuo de datos (escuchar cambios en tiempo real)
///   - WriteBatch: ejecutar múltiples escrituras como una operación atómica

import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/board_model.dart';
import 'models/column_model.dart';
import 'models/task_model.dart';

class BoardRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // =============================================================
  //  BOARDS — Operaciones CRUD para tableros
  // =============================================================

  /// Crear un nuevo tablero CON columnas por defecto
  /// ¿Qué es WriteBatch?
  ///   Permite ejecutar múltiples escrituras (board + 3 columnas)
  ///   como UNA SOLA operación. Si una falla, NINGUNA se guarda.
  ///   Esto evita tableros sin columnas por errores de red.
  Future<BoardModel> createBoard({
    required String title,
    required String ownerId,
  }) async {
    final batch = _firestore.batch();

    // 1. Crear el documento del tablero
    //    .doc() sin parámetros genera un ID único automáticamente
    final boardRef = _firestore.collection('boards').doc();
    final board = BoardModel(
      id: boardRef.id,
      ownerId: ownerId,
      title: title,
      createdAt: DateTime.now(),
    );
    batch.set(boardRef, board.toMap());

    // 2. Crear 3 columnas por defecto
    final defaultColumns = ['Por Hacer', 'En Progreso', 'Terminado'];
    for (int i = 0; i < defaultColumns.length; i++) {
      final colRef = _firestore.collection('columns').doc();
      final column = ColumnModel(
        id: colRef.id,
        boardId: boardRef.id, // Referencia al tablero recién creado
        title: defaultColumns[i],
        position: i, // 0, 1, 2 → define el orden visual
      );
      batch.set(colRef, column.toMap());
    }

    // 3. Ejecutar todo de una vez
    await batch.commit();

    return board;
  }

  /// Escuchar todos los tableros de un usuario (Stream = tiempo real)
  /// Cada vez que el usuario crea o elimina un tablero,
  /// este Stream emite la lista actualizada automáticamente
  Stream<List<BoardModel>> watchBoards(String ownerId) {
    return _firestore
        .collection('boards')
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true) // Más reciente primero
        .snapshots() // Stream de cambios en tiempo real
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BoardModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  /// Eliminar un tablero Y todas sus columnas y tareas
  Future<void> deleteBoard(String boardId) async {
    final batch = _firestore.batch();

    // Eliminar el tablero
    batch.delete(_firestore.collection('boards').doc(boardId));

    // Eliminar todas las columnas de este tablero
    final columns = await _firestore
        .collection('columns')
        .where('boardId', isEqualTo: boardId)
        .get();
    for (final doc in columns.docs) {
      batch.delete(doc.reference);
    }

    // Eliminar todas las tareas de este tablero
    final tasks = await _firestore
        .collection('tasks')
        .where('boardId', isEqualTo: boardId)
        .get();
    for (final doc in tasks.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  // =============================================================
  //  COLUMNS — Operaciones para columnas
  // =============================================================

  /// Escuchar columnas de un tablero, ordenadas por posición
  Stream<List<ColumnModel>> watchColumns(String boardId) {
    return _firestore
        .collection('columns')
        .where('boardId', isEqualTo: boardId)
        .orderBy('position')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ColumnModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // =============================================================
  //  TASKS — Operaciones CRUD para tareas
  // =============================================================

  /// Crear una nueva tarea en una columna específica
  Future<TaskModel> addTask({
    required String boardId,
    required String columnId,
    required String title,
    required String description,
    required int position, // Posición al final de la columna
  }) async {
    final taskRef = _firestore.collection('tasks').doc();
    final task = TaskModel(
      id: taskRef.id,
      boardId: boardId,
      columnId: columnId,
      title: title,
      description: description,
      position: position,
    );
    await taskRef.set(task.toMap());
    return task;
  }

  /// Escuchar tareas de un tablero (Stream = tiempo real)
  /// Trae TODAS las tareas del tablero, sin importar la columna.
  /// Luego en la UI las agrupamos por columnId.
  Stream<List<TaskModel>> watchTasks(String boardId) {
    return _firestore
        .collection('tasks')
        .where('boardId', isEqualTo: boardId)
        .orderBy('position')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TaskModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  /// Actualizar posición de una tarea (al arrastrarla)
  /// Esta es la función MÁS IMPORTANTE para el drag & drop
  Future<void> updateTaskPosition({
    required String taskId,
    required String newColumnId,
    required int newPosition,
  }) async {
    await _firestore.collection('tasks').doc(taskId).update({
      'columnId': newColumnId,
      'position': newPosition,
    });
  }

  /// Actualizar título y descripción de una tarea
  Future<void> updateTask({
    required String taskId,
    required String title,
    required String description,
  }) async {
    await _firestore.collection('tasks').doc(taskId).update({
      'title': title,
      'description': description,
    });
  }

  /// Eliminar una tarea
  Future<void> deleteTask(String taskId) async {
    await _firestore.collection('tasks').doc(taskId).delete();
  }

  /// =========================================================
  /// Reordenar tareas después de un drag & drop
  /// =========================================================
  /// ¿Qué pasa al arrastrar una tarea?
  ///   1. La tarea puede cambiar de COLUMNA (ej: "Por Hacer" → "Terminado")
  ///   2. La tarea cambia de POSICIÓN (ej: de posición 0 a posición 2)
  ///   3. Las otras tareas de ambas columnas deben reordenarse
  ///
  /// ¿Por qué WriteBatch?
  ///   Si actualizamos cada tarea individualmente, la UI puede
  ///   "parpadear" con posiciones intermedias incorrectas.
  ///   WriteBatch hace todo de una vez → la UI se actualiza una sola vez.
  Future<void> reorderTasks(List<TaskModel> updatedTasks) async {
    final batch = _firestore.batch();
    for (final task in updatedTasks) {
      batch.update(_firestore.collection('tasks').doc(task.id), {
        'columnId': task.columnId,
        'position': task.position,
      });
    }
    await batch.commit();
  }
}
