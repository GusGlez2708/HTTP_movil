import '../entities/task.dart';
import '../repositories/tasks_repository.dart';

class UpdateTask {
  final TasksRepository repository;

  UpdateTask(this.repository);

  // El método 'call' permite que la clase sea tratada como una función
  Future<Task> call(Task task) async {
    // Simplemente reenvía la tarea al repositorio para ser actualizada
    return await repository.updateTask(task);
  }
}