/// ===========================================================
/// UserModel — Modelo del usuario
/// ===========================================================
/// ¿Qué es?
///   Una clase Dart que representa un usuario en tu app.
///   Es un "espejo" del documento que guardas en Firestore.
///
/// ¿Por qué se necesita?
///   Firebase Auth te da un objeto `User` con email y uid,
///   pero necesitas tu PROPIO modelo para guardar datos extra
///   (nombre, foto, fecha de creación, etc.) en Firestore.
///
/// ¿Qué es fromMap / toMap?
///   Firestore almacena datos como Map<String, dynamic>.
///   - fromMap: convierte un Map de Firestore → objeto Dart
///   - toMap: convierte objeto Dart → Map para guardar en Firestore

class UserModel {
  final String uid; // ID único del usuario (viene de Firebase Auth)
  final String email; // Correo electrónico
  final String displayName; // Nombre visible
  final DateTime createdAt; // Fecha de registro

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.createdAt,
  });

  /// Convierte un documento de Firestore (Map) a un objeto UserModel
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      // Firestore guarda fechas como Timestamp, lo convertimos a DateTime
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : DateTime.now(),
    );
  }

  /// Convierte el objeto UserModel a un Map para escribir en Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'createdAt': createdAt,
    };
  }
}
