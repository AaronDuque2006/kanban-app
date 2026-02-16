/// ===========================================================
/// AuthProvider — Gestión de estado de autenticación (Riverpod)
/// ===========================================================
/// ¿Qué es un Provider?
///   Un "contenedor" de estado que vive fuera de los widgets.
///   Cualquier widget puede LEER su valor con ref.watch()
///   y EJECUTAR acciones con ref.read().
///
/// ¿Por qué Riverpod y no setState?
///   - setState solo funciona DENTRO de un widget.
///   - Si necesitas el estado del usuario en 5 pantallas diferentes,
///     con setState tendrías que pasar datos manualmente.
///   - Con Riverpod, cualquier widget accede al Provider directamente.
///
/// Tipos de Provider usados aquí:
///   - Provider: expone un valor que NO cambia (el repositorio)
///   - StreamProvider: expone un Stream (authStateChanges)
///   - AsyncNotifierProvider: expone estado + acciones (login, signup)

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_repository.dart';

// -----------------------------------------------------------------
// 1. Provider del Repositorio
// -----------------------------------------------------------------
// Expone una ÚNICA instancia de AuthRepository a toda la app.
// Cualquier widget o provider puede acceder con: ref.read(authRepositoryProvider)
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

// -----------------------------------------------------------------
// 2. StreamProvider del estado de autenticación
// -----------------------------------------------------------------
// Escucha authStateChanges() de Firebase Auth.
// Emite:
//   - User (objeto) cuando hay un usuario logueado
//   - null cuando no hay sesión activa
//
// En la UI lo usas así:
//   final authState = ref.watch(authStateProvider);
//   authState.when(
//     data: (user) => user != null ? BoardScreen() : LoginScreen(),
//     loading: () => CircularProgressIndicator(),
//     error: (e, s) => Text('Error'),
//   );
final authStateProvider = StreamProvider<User?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.authStateChanges();
});

// -----------------------------------------------------------------
// 3. AsyncNotifier para acciones de Auth (Login / Registro)
// -----------------------------------------------------------------
// ¿Qué es un AsyncNotifier?
//   Es una clase que maneja estado asíncrono (loading, error, data).
//   Perfecto para operaciones como login que pueden:
//   - Estar cargando (mientras espera respuesta de Firebase)
//   - Fallar (contraseña incorrecta, email ya existe)
//   - Tener éxito (usuario autenticado)

final authNotifierProvider = AsyncNotifierProvider<AuthNotifier, void>(
  () => AuthNotifier(),
);

class AuthNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    // Estado inicial: no hay nada que cargar
  }

  /// Registrar un nuevo usuario
  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final repo = ref.read(authRepositoryProvider);

    // state = AsyncLoading() → la UI muestra un spinner
    state = const AsyncLoading();

    // AsyncValue.guard ejecuta el código y:
    // - Si tiene éxito: state = AsyncData(resultado)
    // - Si falla: state = AsyncError(error)
    // Así no necesitas try/catch manual
    state = await AsyncValue.guard(() async {
      await repo.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
    });
  }

  /// Iniciar sesión
  Future<void> signIn({required String email, required String password}) async {
    final repo = ref.read(authRepositoryProvider);

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      await repo.signIn(email: email, password: password);
    });
  }

  /// Cerrar sesión
  Future<void> signOut() async {
    final repo = ref.read(authRepositoryProvider);
    await repo.signOut();
  }
}
