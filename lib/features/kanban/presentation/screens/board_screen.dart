/// ===========================================================
/// BoardScreen — Pantalla del tablero Kanban con Drag & Drop
/// ===========================================================
/// Layout VERTICAL: las columnas van de arriba hacia abajo
///   1. Por Hacer (azul)
///   2. En Progreso (naranja)
///   3. Terminado (verde)
///
/// Cada columna tiene un color distinto en su encabezado para
/// identificarla visualmente de un vistazo.
///
/// Se usa DragAndDropLists en eje vertical para permitir
/// arrastrar tareas entre columnas manteniendo el orden visual.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drag_and_drop_lists/drag_and_drop_lists.dart';
import '../../logic/board_provider.dart';
import '../../data/models/column_model.dart';
import '../../data/models/task_model.dart';
import '../widgets/task_card.dart';

class BoardScreen extends ConsumerStatefulWidget {
  final String boardId;
  final String boardTitle;

  const BoardScreen({
    super.key,
    required this.boardId,
    required this.boardTitle,
  });

  @override
  ConsumerState<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends ConsumerState<BoardScreen> {
  // Estado local para Optimistic UI
  List<ColumnModel> _columns = [];
  Map<String, List<TaskModel>> _tasksByColumn = {};

  // =====================================================
  // Colores para cada columna
  // =====================================================
  // Retorna el color según el título de la columna
  Color _getColumnColor(String title) {
    final lowerTitle = title.toLowerCase();
    if (lowerTitle.contains('hacer') || lowerTitle.contains('to do')) {
      return const Color(0xFF3B82F6); // Azul
    } else if (lowerTitle.contains('progreso') ||
        lowerTitle.contains('progress')) {
      return const Color(0xFFF59E0B); // Naranja/Ámbar
    } else if (lowerTitle.contains('terminado') ||
        lowerTitle.contains('done') ||
        lowerTitle.contains('hecho')) {
      return const Color(0xFF10B981); // Verde
    }
    return const Color(0xFF6B7280); // Gris por defecto
  }

  // Ícono según el estado
  IconData _getColumnIcon(String title) {
    final lowerTitle = title.toLowerCase();
    if (lowerTitle.contains('hacer') || lowerTitle.contains('to do')) {
      return Icons.playlist_add_rounded;
    } else if (lowerTitle.contains('progreso') ||
        lowerTitle.contains('progress')) {
      return Icons.trending_up_rounded;
    } else if (lowerTitle.contains('terminado') ||
        lowerTitle.contains('done') ||
        lowerTitle.contains('hecho')) {
      return Icons.check_circle_outline_rounded;
    }
    return Icons.view_column_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final columnsAsync = ref.watch(columnsProvider(widget.boardId));
    final tasksAsync = ref.watch(tasksProvider(widget.boardId));

    return Scaffold(
      appBar: AppBar(title: Text(widget.boardTitle)),
      body: columnsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
        data: (columns) {
          return tasksAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Center(child: Text('Error: $e')),
            data: (allTasks) {
              _columns = columns;
              _tasksByColumn = {};
              for (final col in columns) {
                _tasksByColumn[col.id] =
                    allTasks.where((task) => task.columnId == col.id).toList()
                      ..sort((a, b) => a.position.compareTo(b.position));
              }
              return _buildDragAndDrop(context);
            },
          );
        },
      ),
    );
  }

  /// Construye el DragAndDropLists en eje VERTICAL
  Widget _buildDragAndDrop(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DragAndDropLists(
      // ==========================================
      // VERTICAL: columnas de arriba hacia abajo
      // ==========================================
      axis: Axis.vertical,
      listDragOnLongPress: true,
      itemDragOnLongPress: false,
      listPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemDecorationWhileDragging: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      // Convertir datos en listas Drag & Drop
      children: _columns.map((column) {
        final tasks = _tasksByColumn[column.id] ?? [];
        final columnColor = _getColumnColor(column.title);

        return DragAndDropList(
          // Encabezado con color
          header: _buildColumnHeader(
            context,
            column,
            tasks.length,
            columnColor,
          ),
          // Columna vacía
          contentsWhenEmpty: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Center(
              child: Text(
                'Arrastra tareas aquí',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
          // Tareas
          children: tasks
              .map((task) => DragAndDropItem(child: TaskCard(task: task)))
              .toList(),
          // Decoración de la columna
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: columnColor.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          // Pie: botón agregar tarea
          footer: Padding(
            padding: const EdgeInsets.all(8),
            child: TextButton.icon(
              onPressed: () =>
                  _showAddTaskDialog(context, column, tasks.length),
              icon: Icon(Icons.add, size: 18, color: columnColor),
              label: Text(
                'Agregar tarea',
                style: TextStyle(color: columnColor),
              ),
            ),
          ),
        );
      }).toList(),

      onItemReorder: _onItemReorder,
      onListReorder: (oldListIndex, newListIndex) {},
    );
  }

  /// Maneja el drag & drop
  void _onItemReorder(
    int oldItemIndex,
    int oldListIndex,
    int newItemIndex,
    int newListIndex,
  ) {
    setState(() {
      final oldColumn = _columns[oldListIndex];
      final newColumn = _columns[newListIndex];

      final oldTasks = _tasksByColumn[oldColumn.id]!;
      final movedTask = oldTasks.removeAt(oldItemIndex);

      final updatedTask = movedTask.copyWith(
        columnId: newColumn.id,
        position: newItemIndex,
      );

      final newTasks = _tasksByColumn[newColumn.id]!;
      newTasks.insert(newItemIndex, updatedTask);

      final tasksToUpdate = <TaskModel>[];

      for (int i = 0; i < oldTasks.length; i++) {
        final t = oldTasks[i].copyWith(position: i);
        oldTasks[i] = t;
        tasksToUpdate.add(t);
      }

      if (oldColumn.id != newColumn.id) {
        for (int i = 0; i < newTasks.length; i++) {
          final t = newTasks[i].copyWith(position: i);
          newTasks[i] = t;
          tasksToUpdate.add(t);
        }
      } else {
        for (int i = 0; i < newTasks.length; i++) {
          final t = newTasks[i].copyWith(position: i);
          newTasks[i] = t;
        }
        tasksToUpdate.clear();
        for (final t in newTasks) {
          tasksToUpdate.add(t);
        }
      }

      ref.read(boardRepositoryProvider).reorderTasks(tasksToUpdate);
    });
  }

  /// Encabezado de columna CON COLOR
  Widget _buildColumnHeader(
    BuildContext context,
    ColumnModel column,
    int taskCount,
    Color columnColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: columnColor.withValues(alpha: 0.12),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        children: [
          // Ícono de la columna
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: columnColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getColumnIcon(column.title),
              color: columnColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          // Título
          Expanded(
            child: Text(
              column.title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: columnColor,
              ),
            ),
          ),
          // Badge con contador
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: columnColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$taskCount',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: columnColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Diálogo para agregar tarea
  void _showAddTaskDialog(
    BuildContext context,
    ColumnModel column,
    int currentTaskCount,
  ) {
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
              decoration: const InputDecoration(hintText: 'Título de la tarea'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Descripción (opcional)',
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
                      boardId: widget.boardId,
                      columnId: column.id,
                      title: title,
                      description: descriptionController.text.trim(),
                      position: currentTaskCount,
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
