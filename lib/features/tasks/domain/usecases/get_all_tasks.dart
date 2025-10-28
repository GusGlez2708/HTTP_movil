import '../entities/task.dart';
import '../repositories/tasks_repository.dart';

class GetAllTasks {
  final TasksRepository repository;

  GetAllTasks(this.repository);

  Future<List<Task>> call({required int page, int limit = 20}) async {
    return await repository.getAllTasks(page: page, limit: limit);
  }
}