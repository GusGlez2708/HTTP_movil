import '../entities/task.dart';
import '../repositories/tasks_repository.dart';

class CreateTask {
  final TasksRepository repository;

  CreateTask(this.repository);

  // El método 'call' permite que la clase sea tratada como una función
  Future<Task> call(String title, String description) async {
    final newTask = Task(
      title: title,
      description: description,
    );
    return await repository.createTask(newTask);
  }
}