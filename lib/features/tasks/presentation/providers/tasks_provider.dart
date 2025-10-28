import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/tasks_remote_datasource.dart';
// --- 1. IMPORTA EL LOCAL DATASOURCE ---
import '../../data/datasources/tasks_local_datasource.dart';
import '../../data/repositories/tasks_repository_impl.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../../domain/usecases/create_task.dart';
import '../../domain/usecases/get_task_details.dart';
import '../../domain/usecases/update_task.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_all_tasks.dart';
import '../../domain/usecases/search_tasks.dart';

// --- PROVEEDORES DE INFRAESTRUCTURA ---

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

final remoteDataSourceProvider = Provider<TasksRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return TasksRemoteDataSource(dioClient);
});

// --- 2. AÑADE EL PROVIDER PARA EL LOCAL DATASOURCE ---
final localDataSourceProvider = Provider<TasksLocalDataSource>((ref) {
  // Podríamos inicializarlo aquí, pero es mejor en main.dart
  // Solo devolvemos la implementación.
  return TasksLocalDataSourceImpl();
});


// --- 3. ACTUALIZA EL PROVIDER DEL REPOSITORIO ---
final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  final remoteDataSource = ref.watch(remoteDataSourceProvider);
  // Inyecta también el local datasource
  final localDataSource = ref.watch(localDataSourceProvider);
  return TasksRepositoryImpl(remoteDataSource, localDataSource);
});

// --- PROVEEDORES DE CASOS DE USO ---
final createTaskUseCaseProvider = Provider<CreateTask>((ref) {
  final repository = ref.watch(tasksRepositoryProvider);
  return CreateTask(repository);
});
final getTaskDetailsUseCaseProvider = Provider<GetTaskDetails>((ref) {
  final repository = ref.watch(tasksRepositoryProvider);
  return GetTaskDetails(repository);
});
final updateTaskUseCaseProvider = Provider<UpdateTask>((ref) {
  final repository = ref.watch(tasksRepositoryProvider);
  return UpdateTask(repository);
});
final deleteTaskUseCaseProvider = Provider<DeleteTask>((ref) {
  final repository = ref.watch(tasksRepositoryProvider);
  return DeleteTask(repository);
});
final getAllTasksUseCaseProvider = Provider<GetAllTasks>((ref) {
  final repository = ref.watch(tasksRepositoryProvider);
  return GetAllTasks(repository);
});
final searchTasksUseCaseProvider = Provider<SearchTasks>((ref) {
  final repository = ref.watch(tasksRepositoryProvider);
  return SearchTasks(repository);
});


// --- PROVEEDOR DE ESTADO PARA LA UI (DE DETALLES) ---
final class TasksState {
  const TasksState({this.task, this.isLoading = false, this.error});

  final Task? task;
  final bool isLoading;
  final String? error;

  TasksState copyWith({
    Task? task,
    bool? isLoading,
    String? error,
  }) {
    return TasksState(
      task: task ?? this.task,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class TasksNotifier extends Notifier<TasksState> {
  @override
  TasksState build() {
    return const TasksState();
  }

  Future<void> createTask(Task task) async {
    state = state.copyWith(isLoading: true);
    try {
      final createTask = ref.read(createTaskUseCaseProvider);
      await createTask(task);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> fetchTaskDetails(int id) async {
    state = state.copyWith(isLoading: true);
    try {
      final getTaskDetails = ref.read(getTaskDetailsUseCaseProvider);
      final task = await getTaskDetails(id);
      state = state.copyWith(isLoading: false, task: task);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> toggleTaskCompletion(Task task) async {
    final updatedTask = task.copyWith(completed: !task.completed);
    state = state.copyWith(task: updatedTask);
    try {
      final updateTask = ref.read(updateTaskUseCaseProvider);
      await updateTask(updatedTask);
    } catch (e) {
      state = state.copyWith(task: task); // revert
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      final deleteTask = ref.read(deleteTaskUseCaseProvider);
      await deleteTask(id);
    } catch (e) {
      // handle error
    }
  }
}

final tasksProvider = NotifierProvider<TasksNotifier, TasksState>(() {
  return TasksNotifier();
});
