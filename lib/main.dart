import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/presentation/pages/task_list_page.dart';

Future<void> main() async {
  // Asegura que Flutter esté inicializado
  WidgetsFlutterBinding.ensureInitialized();

  // --- INICIALIZACIÓN DE HIVE ---
  await Hive.initFlutter();
  // Registra el Adapter para tu entidad Task
  if (!Hive.isAdapterRegistered(0)) { // Registra solo si no lo está ya
     Hive.registerAdapter(TaskAdapter()); // Asegúrate de que TaskAdapter exista
  }
  // --- FIN INICIALIZACIÓN HIVE ---

  // Envolvemos toda la app en un "ProviderScope"
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Task Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF667eea)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home: const TaskListPage(),
    );
  }
}