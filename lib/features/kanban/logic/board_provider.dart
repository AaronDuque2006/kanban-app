/// ===========================================================
/// Board Providers — Gestión de estado del Kanban (Riverpod)
/// ===========================================================
/// Aquí definimos los Providers que conectan los datos de Firestore
/// con la UI del tablero.
///
/// Flujo de datos:
///   Firestore → BoardRepository → Providers → UI (Widgets)
///
/// ¿Por qué tantos providers?
///   Cada provider tiene UNA responsabilidad:
///   - boardRepositoryProvider: expone el repositorio
///   - boardsProvider: lista de tableros del usuario
///   - columnsProvider: columnas de un tablero
///   - tasksProvider: tareas de un tablero

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/task_repository.dart';
import '../data/models/board_model.dart';
import '../data/models/column_model.dart';
import '../data/models/task_model.dart';

// -----------------------------------------------------------------
// 1. Provider del Repositorio (singleton)
// -----------------------------------------------------------------
final boardRepositoryProvider = Provider<BoardRepository>((ref) {
  return BoardRepository();
});

// -----------------------------------------------------------------
// 2. StreamProvider: Tableros del usuario actual
// -----------------------------------------------------------------
/// .family<TipoRetorno, TipoParametro> permite pasar un parámetro.
/// Aquí pasamos el ownerId para filtrar tableros por usuario.
///
/// En la UI:
///   final boards = ref.watch(boardsProvider(userId));
///   boards.when(data: ..., loading: ..., error: ...);
final boardsProvider = StreamProvider.family<List<BoardModel>, String>((
  ref,
  ownerId,
) {
  final repo = ref.watch(boardRepositoryProvider);
  return repo.watchBoards(ownerId);
});

// -----------------------------------------------------------------
// 3. StreamProvider: Columnas de un tablero
// -----------------------------------------------------------------
/// Escucha las columnas de un tablero específico.
/// Se usa dentro de BoardScreen para mostrar las columnas.
final columnsProvider = StreamProvider.family<List<ColumnModel>, String>((
  ref,
  boardId,
) {
  final repo = ref.watch(boardRepositoryProvider);
  return repo.watchColumns(boardId);
});

// -----------------------------------------------------------------
// 4. StreamProvider: Tareas de un tablero
// -----------------------------------------------------------------
/// Escucha TODAS las tareas de un tablero.
/// En la UI, las agrupamos por columnId para mostrarlas
/// en la columna correcta.
final tasksProvider = StreamProvider.family<List<TaskModel>, String>((
  ref,
  boardId,
) {
  final repo = ref.watch(boardRepositoryProvider);
  return repo.watchTasks(boardId);
});
