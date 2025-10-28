import '../repositories/tasks_repository.dart';

class DeleteTask {
  final TasksRepository repository;

  DeleteTask(this.repository);

  // El método 'call' permite que la clase sea tratada como una función
  Future<void> call(int taskId) async {
    // Simplemente reenvía el ID al repositorio para ser borrado
    return await repository.deleteTask(taskId);
  }
}