import '../entities/task.dart';
import '../repositories/tasks_repository.dart';

class SearchTasks {
  final TasksRepository repository;

  SearchTasks(this.repository);

  Future<List<Task>> call({
    required String query,
    required int page,
    int limit = 20,
  }) async {
    return await repository.searchTasks(
      query: query,
      page: page,
      limit: limit,
    );
  }
}