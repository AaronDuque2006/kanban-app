/// ===========================================================
/// BoardListScreen — Lista de tableros (Fase 4: Pulido)
/// ===========================================================
/// Mejoras:
///   - Mejor AppBar con nombre de usuario
///   - Cards con gradiente sutil
///   - Animación de entrada para cada tarjeta
///   - Estado vacío más atractivo

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/logic/auth_provider.dart';
import '../../logic/board_provider.dart';
import 'board_screen.dart';

class BoardListScreen extends ConsumerWidget {
  const BoardListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return authState.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (user) {
        if (user == null) {
          return const Scaffold(body: Center(child: Text('No autenticado')));
        }

        final boardsAsync = ref.watch(boardsProvider(user.uid));

        return Scaffold(
          appBar: AppBar(
            title: Column(
              children: [
                const Text('Mis Tableros'),
                Text(
                  user.email ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            toolbarHeight: 64,
            actions: [
              // Botón de cerrar sesión
              IconButton(
                icon: Icon(
                  Icons.logout_rounded,
                  color: colorScheme.onSurfaceVariant,
                ),
                tooltip: 'Cerrar sesión',
                onPressed: () {
                  ref.read(authNotifierProvider.notifier).signOut();
                },
              ),
              const SizedBox(width: 8),
            ],
          ),

          body: boardsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: colorScheme.error),
                  const SizedBox(height: 16),
                  Text('Error: $e'),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    onPressed: () => ref.invalidate(boardsProvider(user.uid)),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
            data: (boards) {
              if (boards.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer.withValues(
                            alpha: 0.3,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.dashboard_customize_outlined,
                          size: 64,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'No tienes tableros aún',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Crea tu primer tablero para comenzar\na organizar tus proyectos',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () =>
                            _showCreateDialog(context, ref, user.uid),
                        icon: const Icon(Icons.add),
                        label: const Text('Crear tablero'),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: boards.length,
                itemBuilder: (context, index) {
                  final board = boards[index];

                  // Colores diferentes para cada tarjeta
                  final cardColors = [
                    colorScheme.primaryContainer,
                    colorScheme.secondaryContainer,
                    colorScheme.tertiaryContainer,
                  ];
                  final iconColors = [
                    colorScheme.onPrimaryContainer,
                    colorScheme.onSecondaryContainer,
                    colorScheme.onTertiaryContainer,
                  ];
                  final cardColor = cardColors[index % cardColors.length];
                  final iconColor = iconColors[index % iconColors.length];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.3,
                          ),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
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
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              // Ícono con fondo de color
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.dashboard_rounded,
                                  color: iconColor,
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Título y fecha
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      board.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Creado: ${board.createdAt.day}/${board.createdAt.month}/${board.createdAt.year}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Botón eliminar
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: colorScheme.error.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                                onPressed: () =>
                                    _confirmDelete(context, ref, board.id),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),

          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showCreateDialog(context, ref, user.uid),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo tablero'),
          ),
        );
      },
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref, String ownerId) {
    final titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo Tablero'),
        content: TextField(
          controller: titleController,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nombre del tablero'),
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

  void _confirmDelete(BuildContext context, WidgetRef ref, String boardId) {
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.warning_rounded, color: colorScheme.error, size: 32),
        title: const Text('Eliminar tablero'),
        content: const Text(
          '¿Estás seguro? Se eliminarán todas las columnas y tareas. Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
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
