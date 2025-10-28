import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/task.dart';

abstract class TasksLocalDataSource {
  Future<void> initDb();
  Future<List<Task>> getCachedTasks();
  Future<void> cacheTasks(List<Task> tasks);
  Future<void> clearCache();
}

class TasksLocalDataSourceImpl implements TasksLocalDataSource {
  final String _boxName = 'tasks_box';
  Box<Task>? _taskBox;

  // Método para asegurar que Hive está inicializado y la caja abierta
  Future<Box<Task>> _getBox() async {
    if (_taskBox == null || !_taskBox!.isOpen) {
      await initDb(); // Llama a init si no está listo
    }
    // Aseguramos que _taskBox no sea nulo después de initDb
    if (_taskBox == null) {
       throw Exception("Hive box '$_boxName' could not be opened.");
    }
    return _taskBox!;
  }

  @override
  Future<void> initDb() async {
    // Solo abre la caja si no está ya abierta
    if (_taskBox == null || !_taskBox!.isOpen) {
       _taskBox = await Hive.openBox<Task>(_boxName);
    }
  }

  @override
  Future<List<Task>> getCachedTasks() async {
    final box = await _getBox();
    // Devuelve todos los valores de la caja como una lista
    return box.values.toList();
  }

  @override
  Future<void> cacheTasks(List<Task> tasks) async {
    final box = await _getBox();
    await clearCache(); // Limpia antes de guardar la nueva lista (estrategia simple)
    // Hive necesita un Map<dynamic, Task> donde la key sea única
    final Map<dynamic, Task> taskMap = { for (var task in tasks) task.id : task };
    await box.putAll(taskMap);
  }

  @override
  Future<void> clearCache() async {
    final box = await _getBox();
    await box.clear();
  }
}