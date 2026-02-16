/// ===========================================================
/// BoardModel — Modelo del Tablero Kanban
/// ===========================================================
/// Representa un tablero (ej: "Proyecto Web", "Tareas del Hogar").
/// Cada usuario puede tener múltiples tableros.
///
/// ¿Por qué separar Board, Column y Task en modelos distintos?
///   - Cada uno tiene su propio ciclo de vida (CRUD independiente)
///   - Un Board se crea una vez, pero sus Tasks cambian constantemente
///   - Permite hacer queries eficientes en Firestore:
///     "Dame todos los boards de este usuario" sin traer las tasks

import 'package:cloud_firestore/cloud_firestore.dart';

class BoardModel {
  final String id; // ID único del tablero (generado por Firestore)
  final String ownerId; // UID del usuario dueño (de Firebase Auth)
  final String title; // Nombre del tablero ("Mi Proyecto")
  final DateTime createdAt;

  BoardModel({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.createdAt,
  });

  /// Firestore → Dart
  factory BoardModel.fromMap(Map<String, dynamic> map, String docId) {
    return BoardModel(
      id: docId, // El ID viene del documento, no del mapa
      ownerId: map['ownerId'] ?? '',
      title: map['title'] ?? '',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  /// Dart → Firestore
  /// Nota: NO incluimos 'id' porque Firestore ya lo usa como ID del documento
  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'title': title,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
