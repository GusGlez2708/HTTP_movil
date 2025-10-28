import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../models/task_model.dart';

class TasksRemoteDataSource {
  final DioClient _dioClient;

  TasksRemoteDataSource(this._dioClient);

  // POST (Sin cambios)
  Future<TaskModel> createTask(TaskModel task) async {
    final response = await _dioClient.post('/posts', data: task.toJson());
    return TaskModel.fromJson(response.data);
  }

  // GET (Sin cambios)
  Future<TaskModel> getTaskDetails(int taskId) async {
    final response = await _dioClient.get('/posts/$taskId');
    return TaskModel.fromJson(response.data);
  }

  // GET ALL (Modificado para paginación)
  Future<List<TaskModel>> getAllTasks({required int page, int limit = 20}) async {
    final response = await _dioClient.get(
      '/posts',
      queryParams: {'_page': page, '_limit': limit},
    );
    return (response.data as List)
        .map((json) => TaskModel.fromJson(json))
        .toList();
  }
  
  // --- AÑADE ESTE MÉTODO ---
  // GET (Search)
  Future<List<TaskModel>> searchTasks({
    required String query,
    required int page,
    int limit = 20,
  }) async {
    final response = await _dioClient.get(
      '/posts',
      queryParams: {
        'title_like': query, // JSONPlaceholder usa title_like para buscar
        '_page': page,
        '_limit': limit,
      },
    );
    return (response.data as List)
        .map((json) => TaskModel.fromJson(json))
        .toList();
  }

  // PUT (Sin cambios)
  Future<TaskModel> updateTask(int taskId, TaskModel task) async {
    final response = await _dioClient.put(
      '/posts/$taskId',
      data: task.toJson(),
    );
    return TaskModel.fromJson(response.data);
  }

  // DELETE (Sin cambios)
  Future<void> deleteTask(int taskId) async {
    await _dioClient.delete('/posts/$taskId');
  }
}