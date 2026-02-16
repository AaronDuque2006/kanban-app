/// ===========================================================
/// BoardScreen — Pantalla del tablero Kanban individual
/// ===========================================================
/// Muestra las columnas (To Do, In Progress, Done) con sus tareas.
/// Por ahora sin drag & drop (eso es Fase 3).
///
/// Conceptos nuevos:
///   - Múltiples StreamProviders en una pantalla
///   - Agrupar datos por columna usando Map
///   - ListView horizontal para columnas dentro de un Row

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../logic/board_provider.dart';
import '../../data/models/task_model.dart';
import '../widgets/kanban_column.dart';

class BoardScreen extends ConsumerWidget {
  final String boardId;
  final String boardTitle;

  const BoardScreen({
    super.key,
    required this.boardId,
    required this.boardTitle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Escuchar columnas Y tareas del tablero al mismo tiempo
    final columnsAsync = ref.watch(columnsProvider(boardId));
    final tasksAsync = ref.watch(tasksProvider(boardId));

    return Scaffold(
      appBar: AppBar(title: Text(boardTitle)),
      body: columnsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
        data: (columns) {
          return tasksAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Center(child: Text('Error: $e')),
            data: (allTasks) {
              // -----------------------------------------------
              // Agrupar tareas por columna
              // -----------------------------------------------
              // Creamos un Map donde:
              //   key = columnId
              //   value = lista de tareas de esa columna
              //
              // Ejemplo:
              //   { 'col1': [tarea1, tarea2], 'col2': [tarea3] }
              final tasksByColumn = <String, List<TaskModel>>{};
              for (final col in columns) {
                tasksByColumn[col.id] =
                    allTasks.where((task) => task.columnId == col.id).toList()
                      // Ordenar por posición dentro de cada columna
                      ..sort((a, b) => a.position.compareTo(b.position));
              }

              // -----------------------------------------------
              // UI: Columnas horizontales (scroll lateral)
              // -----------------------------------------------
              return ListView.builder(
                // scrollDirection horizontal permite deslizar
                // las columnas de izquierda a derecha
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                itemCount: columns.length,
                itemBuilder: (context, index) {
                  final column = columns[index];
                  final columnTasks = tasksByColumn[column.id] ?? [];

                  // Cada columna es un widget KanbanColumn
                  return KanbanColumn(
                    column: column,
                    tasks: columnTasks,
                    boardId: boardId,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
