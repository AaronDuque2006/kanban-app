/// ===========================================================
/// KanbanColumn — Widget de una columna del tablero
/// ===========================================================
/// Muestra una columna vertical con su título y lista de tareas.
/// Incluye un botón para agregar tareas a esta columna.
///
/// ¿Por qué es un widget separado?
///   - Reutilización: cada columna usa el mismo widget
///   - Organización: el código de BoardScreen no se hace enorme
///   - Testing: puedes probar una columna aislada

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../logic/board_provider.dart';
import '../../data/models/column_model.dart';
import '../../data/models/task_model.dart';
import 'task_card.dart';

class KanbanColumn extends ConsumerWidget {
  final ColumnModel column;
  final List<TaskModel> tasks;
  final String boardId;

  const KanbanColumn({
    super.key,
    required this.column,
    required this.tasks,
    required this.boardId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      // Ancho fijo para cada columna (estilo Kanban)
      width: 300,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        // Color de fondo sutil para diferenciar columnas
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        child: Column(
          children: [
            // --- Encabezado de la columna ---
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Título de la columna
                  Expanded(
                    child: Text(
                      column.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // Contador de tareas
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${tasks.length}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Botón para agregar tarea
                  IconButton(
                    icon: const Icon(Icons.add, size: 20),
                    onPressed: () => _showAddTaskDialog(context, ref),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // --- Lista de tareas ---
            Expanded(
              child: tasks.isEmpty
                  ? const Center(
                      child: Text(
                        'Sin tareas',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        return TaskCard(task: tasks[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// Diálogo para agregar una nueva tarea
  void _showAddTaskDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Nueva tarea en "${column.title}"'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Título de la tarea',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final title = titleController.text.trim();
              if (title.isNotEmpty) {
                await ref
                    .read(boardRepositoryProvider)
                    .addTask(
                      boardId: boardId,
                      columnId: column.id,
                      title: title,
                      description: descriptionController.text.trim(),
                      // Agregar al final: posición = cantidad actual de tareas
                      position: tasks.length,
                    );
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }
}
