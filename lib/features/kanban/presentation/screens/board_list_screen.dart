/// ===========================================================
/// BoardListScreen — Pantalla de la lista de tableros
/// ===========================================================
/// Esta es la pantalla principal después del login.
/// Muestra todos los tableros del usuario y permite crear nuevos.
///
/// Conceptos usados:
///   - ConsumerWidget: StatelessWidget + Riverpod
///   - ref.watch: escucha cambios del StreamProvider
///   - AsyncValue.when: maneja loading/error/data
///   - showDialog: muestra un diálogo para crear tablero

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/logic/auth_provider.dart';
import '../../logic/board_provider.dart';
import 'board_screen.dart';

class BoardListScreen extends ConsumerWidget {
  const BoardListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Obtener el usuario actual de Firebase Auth
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (user) {
        if (user == null) {
          return const Scaffold(body: Center(child: Text('No autenticado')));
        }

        // Escuchar los tableros del usuario actual
        final boardsAsync = ref.watch(boardsProvider(user.uid));

        return Scaffold(
          appBar: AppBar(
            title: const Text('Mis Tableros'),
            actions: [
              // Botón de cerrar sesión
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  ref.read(authNotifierProvider.notifier).signOut();
                },
              ),
            ],
          ),

          // Contenido principal
          body: boardsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Center(child: Text('Error: $e')),
            data: (boards) {
              if (boards.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.dashboard_outlined,
                        size: 80,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No tienes tableros aún',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Presiona + para crear tu primer tablero',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              // ListView.builder: crea items bajo demanda (eficiente)
              // Solo renderiza los items visibles en pantalla
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: boards.length,
                itemBuilder: (context, index) {
                  final board = boards[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(Icons.dashboard, color: Colors.blue),
                      title: Text(
                        board.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Creado: ${board.createdAt.day}/${board.createdAt.month}/${board.createdAt.year}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => _confirmDelete(context, ref, board.id),
                      ),
                      // Al tocar, navegar al tablero
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BoardScreen(
                              boardId: board.id,
                              boardTitle: board.title,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),

          // Botón flotante para crear nuevo tablero
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showCreateDialog(context, ref, user.uid),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  /// Muestra un diálogo para crear un nuevo tablero
  void _showCreateDialog(BuildContext context, WidgetRef ref, String ownerId) {
    final titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo Tablero'),
        content: TextField(
          controller: titleController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Nombre del tablero',
            border: OutlineInputBorder(),
          ),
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
                    .createBoard(title: title, ownerId: ownerId);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );
  }

  /// Confirmar eliminación de un tablero
  void _confirmDelete(BuildContext context, WidgetRef ref, String boardId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar tablero'),
        content: const Text(
          '¿Estás seguro? Se eliminarán todas las columnas y tareas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await ref.read(boardRepositoryProvider).deleteBoard(boardId);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
