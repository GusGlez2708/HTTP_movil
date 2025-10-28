import '../entities/task.dart';

abstract class TasksRepository {
  Future<Task> createTask(Task task);
  Future<Task> getTaskDetails(int taskId);
  Future<Task> updateTask(Task task); 
  Future<void> deleteTask(int taskId); 
  
  // Modificado para paginación
  Future<List<Task>> getAllTasks({required int page, int limit = 20});
  
  // Nuevo para búsqueda
  Future<List<Task>> searchTasks({
    required String query,
    required int page,
    int limit = 20,
  });
}