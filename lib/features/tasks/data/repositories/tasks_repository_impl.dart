import 'package:smart_task_manager/features/tasks/data/models/task_model.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../datasources/tasks_remote_datasource.dart';
// --- 1. IMPORTA EL LOCAL DATASOURCE ---
import '../datasources/tasks_local_datasource.dart';


import '../../../../core/network/network_exceptions.dart';

class TasksRepositoryImpl implements TasksRepository {
  final TasksRemoteDataSource _remoteDataSource;
  // --- 2. AÑADE EL LOCAL DATASOURCE ---
  final TasksLocalDataSource _localDataSource;

  // --- 3. ACTUALIZA EL CONSTRUCTOR ---
  TasksRepositoryImpl(this._remoteDataSource, this._localDataSource);

  @override
  Future<Task> createTask(Task task) async {
    final taskModel = TaskModel(
      title: task.title,
      description: task.description,
      completed: task.completed,
    );
    final createdTaskModel = await _remoteDataSource.createTask(taskModel);
    return Task(
      id: createdTaskModel.id,
      title: createdTaskModel.title,
      description: createdTaskModel.description,
      completed: createdTaskModel.completed,
    );
  }

  @override
  Future<Task> getTaskDetails(int taskId) async {
    final taskModel = await _remoteDataSource.getTaskDetails(taskId);
    return Task(
      id: taskModel.id,
      title: taskModel.title,
      description: taskModel.description,
      completed: taskModel.completed,
    );
  }

  @override
  Future<Task> updateTask(Task task) async {
    final taskModel = TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      completed: task.completed,
    );
    final updatedTaskModel = await _remoteDataSource.updateTask(task.id!, taskModel);
    return Task(
      id: updatedTaskModel.id,
      title: updatedTaskModel.title,
      description: updatedTaskModel.description,
      completed: updatedTaskModel.completed,
    );
  }

  @override
  Future<void> deleteTask(int taskId) async {
    await _remoteDataSource.deleteTask(taskId);
  }

  // --- MÉTODO GETALLTASKS MODIFICADO CON CACHÉ ---
  @override
  Future<List<Task>> getAllTasks({required int page, int limit = 20}) async {
    // Para esta implementación simple, solo cacheamos la PRIMERA página.
    // Para paginación real con caché, se necesitaría lógica más compleja.
    if (page == 1) {
      try {
        // Intenta obtener de la red
        final taskModels = await _remoteDataSource.getAllTasks(page: page, limit: limit);
        final tasks = taskModels.map((model) => Task(
                id: model.id, title: model.title, description: model.description, completed: model.completed))
            .toList();

        // Guarda en caché local si tuvo éxito
        await _localDataSource.cacheTasks(tasks);
        return tasks;

      } on NetworkException catch (e) {
        // Si falla por conexión, intenta leer del caché
        if (e.message.contains('No internet connection')) {
          try {
             print("⚠️ No connection, loading from cache...");
             return await _localDataSource.getCachedTasks();
          } catch (cacheError) {
             // Si falla el caché también, lanza el error original de red
             throw e;
          }
        } else {
          // Si es otro error de red, relánzalo
          rethrow;
        }
      } catch (e) {
         // Si es cualquier otro error, envuélvelo
        throw NetworkException('Failed to fetch tasks list: ${e.toString()}');
      }
    } else {
      // Para páginas > 1, obtener directamente de la red (sin caché)
      try {
         final taskModels = await _remoteDataSource.getAllTasks(page: page, limit: limit);
         return taskModels.map((model) => Task(
                id: model.id, title: model.title, description: model.description, completed: model.completed))
            .toList();
      } on NetworkException {
          rethrow;
      } catch (e) {
        throw NetworkException('Failed to fetch tasks list page $page: ${e.toString()}');
      }
    }
  }

  // --- MÉTODO SEARCHTASKS MODIFICADO CON CACHÉ (SIMPLE) ---
  @override
  Future<List<Task>> searchTasks({
    required String query,
    required int page,
    int limit = 20,
  }) async {
    // La búsqueda NO usará caché en esta implementación simple.
    try {
      final taskModels = await _remoteDataSource.searchTasks(
        query: query,
        page: page,
        limit: limit,
      );
      return taskModels
          .map((model) => Task(
                id: model.id,
                title: model.title,
                description: model.description,
                completed: model.completed,
              ))
          .toList();
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw NetworkException('Failed to search tasks: ${e.toString()}');
    }
  }
}