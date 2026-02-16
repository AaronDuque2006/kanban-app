/// ===========================================================
/// AuthRepository — Repositorio de Autenticación
/// ===========================================================
/// ¿Qué es un "Repositorio"?
///   Es una clase que ENCAPSULA toda la comunicación con un
///   servicio externo (en este caso Firebase Auth y Firestore).
///   La UI nunca habla directo con Firebase, siempre pasa por aquí.
///
/// ¿Por qué separarlo?
///   1. Si mañana cambias de Firebase a Supabase, solo tocas ESTE archivo.
///   2. Puedes probar la lógica con datos falsos (mock) sin Firebase real.
///   3. Mantiene la UI limpia — los widgets solo muestran datos.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/user_model.dart';

class AuthRepository {
  // Instancias de los servicios de Firebase
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // -------------------------------------------------------
  // REGISTRO — Crea cuenta + guarda perfil en Firestore
  // -------------------------------------------------------
  /// ¿Qué hace?
  ///   1. Crea una cuenta en Firebase Auth (email + contraseña)
  ///   2. Con el uid generado, crea un documento en la colección 'users'
  ///   3. Retorna el UserModel creado
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    // Paso 1: Crear cuenta en Firebase Auth
    // createUserWithEmailAndPassword retorna un UserCredential
    // que contiene el objeto User con el uid generado
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Paso 2: Crear el modelo de usuario con los datos
    final user = UserModel(
      uid: credential.user!.uid, // uid generado por Firebase Auth
      email: email,
      displayName: displayName,
      createdAt: DateTime.now(),
    );

    // Paso 3: Guardar el perfil en Firestore
    // .doc(user.uid) usa el uid como ID del documento
    // así el documento tiene el MISMO id que en Auth
    await _firestore.collection('users').doc(user.uid).set(user.toMap());

    return user;
  }

  // -------------------------------------------------------
  // LOGIN — Inicia sesión con email y contraseña
  // -------------------------------------------------------
  /// ¿Qué hace?
  ///   Verifica las credenciales en Firebase Auth.
  ///   Si son correctas, retorna el User de Firebase.
  ///   Si son incorrectas, lanza una excepción (FirebaseAuthException).
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  // -------------------------------------------------------
  // CERRAR SESIÓN
  // -------------------------------------------------------
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // -------------------------------------------------------
  // ESTADO ACTUAL — ¿Hay un usuario logueado?
  // -------------------------------------------------------
  /// authStateChanges() retorna un Stream<User?>
  /// - Emite el User actual cuando alguien inicia sesión
  /// - Emite null cuando alguien cierra sesión
  /// Esto permite que la app REACCIONE automáticamente a cambios de auth
  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  /// Retorna el usuario actualmente logueado (o null)
  User? get currentUser => _auth.currentUser;
}
