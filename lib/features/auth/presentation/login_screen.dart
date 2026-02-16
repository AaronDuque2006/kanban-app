/// ===========================================================
/// LoginScreen — Pantalla de Inicio de Sesión
/// ===========================================================
/// ¿Qué es ConsumerStatefulWidget?
///   Es como StatefulWidget PERO con acceso a Riverpod.
///   - StatefulWidget → puede usar setState
///   - ConsumerStatefulWidget → puede usar setState + ref.watch/ref.read
///
/// ¿Por qué StatefulWidget y no StatelessWidget?
///   Porque necesitamos TextEditingController para los campos de texto.
///   Los controllers necesitan crearse en initState y limpiarse en dispose.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../logic/auth_provider.dart';
import 'register_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // Controllers: controlan el texto de cada campo
  // Son objetos que "escuchan" lo que el usuario escribe
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // GlobalKey para el Form: permite validar todos los campos a la vez
  final _formKey = GlobalKey<FormState>();

  // Para mostrar/ocultar la contraseña
  bool _obscurePassword = true;

  @override
  void dispose() {
    // SIEMPRE limpiar los controllers cuando la pantalla se destruye
    // Si no, se quedan en memoria (memory leak)
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Función que se ejecuta al presionar "Iniciar Sesión"
  Future<void> _handleLogin() async {
    // Valida todos los campos del Form
    if (!_formKey.currentState!.validate()) return;

    // ref.read lee el provider UNA vez (para ejecutar acciones)
    // ref.watch escucha cambios continuamente (para la UI)
    await ref
        .read(authNotifierProvider.notifier)
        .signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    // Escuchar el estado del AuthNotifier para mostrar errores o loading
    final authState = ref.watch(authNotifierProvider);

    // ref.listen: ejecuta código cuando el estado CAMBIA
    // A diferencia de ref.watch, no reconstruye el widget
    // Solo ejecuta el callback (perfecto para mostrar SnackBars)
    ref.listen(authNotifierProvider, (previous, next) {
      if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${next.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- Título ---
                  const Icon(Icons.dashboard, size: 80, color: Colors.blue),
                  const SizedBox(height: 16),
                  const Text(
                    'Kanban App',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Inicia sesión para continuar',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),

                  // --- Campo Email ---
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    // Validador: retorna null si es válido, String si hay error
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ingresa tu correo';
                      }
                      if (!value.contains('@')) {
                        return 'Ingresa un correo válido';
                      }
                      return null; // válido
                    },
                  ),
                  const SizedBox(height: 16),

                  // --- Campo Contraseña ---
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword, // Oculta el texto
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outlined),
                      border: const OutlineInputBorder(),
                      // Botón para mostrar/ocultar contraseña
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ingresa tu contraseña';
                      }
                      if (value.length < 6) {
                        return 'La contraseña debe tener al menos 6 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // --- Botón de Login ---
                  FilledButton(
                    // Si está cargando, desactiva el botón (onPressed: null)
                    onPressed: authState is AsyncLoading ? null : _handleLogin,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: authState is AsyncLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Iniciar Sesión',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                  const SizedBox(height: 16),

                  // --- Enlace a Registro ---
                  TextButton(
                    onPressed: () {
                      // Navigator.push agrega una pantalla encima de la actual
                      // MaterialPageRoute crea la animación de transición
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text('¿No tienes cuenta? Regístrate'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
