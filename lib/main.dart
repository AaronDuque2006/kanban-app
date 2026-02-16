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
import 'features/auth/logic/auth_provider.dart';
import 'features/auth/presentation/login_screen.dart';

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
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      // AuthGate decide: ¿hay usuario logueado? → Tablero, ¿no? → Login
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
          // HAY usuario logueado → mostrar pantalla principal
          // (Por ahora un placeholder, lo reemplazaremos con BoardScreen)
          return Scaffold(
            appBar: AppBar(
              title: const Text('Mis Tableros'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () {
                    ref.read(authNotifierProvider.notifier).signOut();
                  },
                ),
              ],
            ),
            body: Center(
              child: Text(
                '¡Bienvenido, ${user.email}!\n\nAquí irá el tablero Kanban.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          );
        } else {
          // NO hay usuario → mostrar Login
          return const LoginScreen();
        }
      },
    );
  }
}
