import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';

void main() async {
  // 1. Asegura que Flutter esté listo antes de código async
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inicializa Firebase con la config generada por flutterfire
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. ProviderScope envuelve la app para que Riverpod funcione
  runApp(const ProviderScope(child: KanbanApp()));
}

class KanbanApp extends StatelessWidget {
  const KanbanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kanban App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text('¡Firebase conectado! 🔥'),
        ),
      ),
    );
  }
}