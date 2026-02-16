/// ===========================================================
/// main.dart — Punto de entrada de la aplicación
/// ===========================================================
/// Este archivo hace 3 cosas:
///   1. Inicializa Firebase
///   2. Envuelve la app con ProviderScope (Riverpod)
///   3. Decide qué pantalla mostrar según el estado de autenticación

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/logic/auth_provider.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/kanban/presentation/screens/board_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ProviderScope(child: KanbanApp()));
}

class KanbanApp extends StatelessWidget {
  const KanbanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kanban App',
      debugShowCheckedModeBanner: false,
      // Tema claro y oscuro desde nuestro archivo centralizado
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      // ThemeMode.system = sigue la preferencia del dispositivo
      themeMode: ThemeMode.system,
      home: const AuthGate(),
    );
  }
}

/// ===========================================================
/// AuthGate — Widget que decide qué pantalla mostrar
/// ===========================================================
/// ¿Por qué ConsumerWidget?
///   Es como StatelessWidget PERO con acceso a Riverpod (ref).
///   No necesita State porque no tiene TextControllers ni variables locales.
///
/// ¿Cómo funciona?
///   ref.watch(authStateProvider) escucha el Stream de Firebase Auth.
///   Cada vez que el usuario inicia o cierra sesión,
///   este widget se reconstruye automáticamente.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // authStateProvider es un StreamProvider<User?>
    // ref.watch lo convierte en AsyncValue con 3 estados:
    final authState = ref.watch(authStateProvider);

    return authState.when(
      // Estado: cargando (verificando si hay sesión guardada)
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),

      // Estado: error (problema con Firebase)
      error: (error, stack) =>
          Scaffold(body: Center(child: Text('Error: $error'))),

      // Estado: datos recibidos
      data: (user) {
        if (user != null) {
          // HAY usuario logueado → mostrar lista de tableros
          return const BoardListScreen();
        } else {
          // NO hay usuario → mostrar Login
          return const LoginScreen();
        }
      },
    );
  }
}
