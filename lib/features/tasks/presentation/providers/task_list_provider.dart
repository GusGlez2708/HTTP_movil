import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:smart_task_manager/features/tasks/domain/usecases/get_all_tasks.dart';
import 'package:smart_task_manager/features/tasks/domain/usecases/search_tasks.dart';
import '../../domain/entities/task.dart';
// --- 1. IMPORTA EL LOCAL DATASOURCE PROVIDER ---
import '../../data/datasources/tasks_local_datasource.dart';
import 'tasks_provider.dart';

part 'task_list_provider.freezed.dart';

// --- ESTADO PARA LA LISTA ---
enum TaskListStatus { initial, loading, success, failure }

@freezed
class TaskListState with _$TaskListState {
  const factory TaskListState({
    @Default(TaskListStatus.initial) TaskListStatus status,
    @Default([]) List<Task> tasks,
    @Default(1) int currentPage,
    @Default(false) bool hasReachedMax,
    @Default('') String query,
    String? errorMessage,
  }) = _TaskListState;
}

// --- NOTIFIER PARA LA LISTA ---

class TaskListNotifier extends StateNotifier<TaskListState> {
  TaskListNotifier({
    required this.getAllTasks,
    required this.searchTasks,
    // --- 2. INYECTA EL LOCAL DATASOURCE ---
    required this.localDataSource, 
  }) : super(const TaskListState()) {
    _initLoad(); // Carga inicial que considera caché
  }

  final GetAllTasks getAllTasks;
  final SearchTasks searchTasks;
  // --- 3. GUARDA EL LOCAL DATASOURCE ---
  final TasksLocalDataSource localDataSource; 
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  // --- NUEVO MÉTODO PARA CARGA INICIAL ---
  Future<void> _initLoad() async {
     state = state.copyWith(status: TaskListStatus.loading);
     try {
       // Intenta cargar del caché primero
       final cachedTasks = await localDataSource.getCachedTasks();
       if (cachedTasks.isNotEmpty) {
          print("💾 Loaded initial data from cache.");
          state = state.copyWith(status: TaskListStatus.success, tasks: cachedTasks, currentPage: 2); // Asumimos que el caché es la página 1
       }
       // Luego, intenta cargar de la red (incluso si el caché funcionó)
       await fetchTasks(isInitialLoad: true);
     } catch (e) {
       // Si todo falla (ni caché ni red), muestra error
       state = state.copyWith(status: TaskListStatus.failure, errorMessage: e.toString());
     }
  }


  // --- MÉTODOS DE BÚSQUEDA Y PAGINACIÓN (ACTUALIZADOS) ---

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query == state.query && state.status != TaskListStatus.initial) return; // Evita recargar si no hay cambio
      
      state = state.copyWith(
        query: query,
        status: TaskListStatus.initial, // Pone en initial para forzar carga
        tasks: [],
        currentPage: 1,
        hasReachedMax: false,
      );
      fetchTasks(); // Llama a fetchTasks que ahora maneja initial/loading
    });
  }

  Future<void> fetchTasks({bool isInitialLoad = false}) async {
    // Si ya estamos cargando o hemos llegado al máximo (y no es carga inicial forzada)
    if ((state.status == TaskListStatus.loading || state.hasReachedMax) && !isInitialLoad ) return;

    // Si es carga inicial, no ponemos loading si ya tenemos data del caché
    if (!isInitialLoad || state.tasks.isEmpty) {
       state = state.copyWith(status: TaskListStatus.loading);
    }

    try {
      final List<Task> tasks;
      // Decide qué caso de uso llamar
      if (state.query.isEmpty) {
        tasks = await getAllTasks(page: state.currentPage);
      } else {
        tasks = await searchTasks(
          query: state.query,
          page: state.currentPage,
        );
      }

      if (tasks.isEmpty) {
        // Se llegó al final
        state = state.copyWith(
          status: TaskListStatus.success,
          hasReachedMax: true,
          // Mantiene las tareas existentes si es una página posterior vacía
          tasks: state.currentPage == 1 ? [] : state.tasks 
        );
      } else {
        // Añade o reemplaza las tareas
        state = state.copyWith(
          status: TaskListStatus.success,
          // Si es la página 1, reemplaza; si no, añade.
          tasks: state.currentPage == 1 ? tasks : (List.of(state.tasks)..addAll(tasks)), 
          currentPage: state.currentPage + 1,
          hasReachedMax: false, // Resetea por si acaso
        );
         // Si fue la página 1 de getAllTasks, guarda en caché
         if (state.query.isEmpty && state.currentPage == 2) { // currentPage ya se incrementó
            await localDataSource.cacheTasks(tasks);
            print("💾 Saved page 1 to cache.");
         }
      }
    } catch (e) {
       // Si falla la red Y NO tenemos datos cacheados de antes
       if (state.tasks.isEmpty) {
          state = state.copyWith(
             status: TaskListStatus.failure,
             errorMessage: e.toString(),
          );
       } else {
          // Si falla la red pero SÍ tenemos datos cacheados, nos quedamos en success
          // pero podríamos mostrar un pequeño error o log
          print("⚠️ Network error fetching page ${state.currentPage}, showing cached data. Error: $e");
          state = state.copyWith(status: TaskListStatus.success, hasReachedMax: true); // Asumimos fin si falla red
       }
    }
  }

  // Método para refrescar la lista (pull-to-refresh)
  Future<void> refresh() async {
    // Limpia caché local al refrescar
    await localDataSource.clearCache(); 
    state = state.copyWith(
      status: TaskListStatus.initial, // Pone en initial para forzar recarga
      tasks: [], // Limpia la lista actual
      currentPage: 1,
      hasReachedMax: false,
    );
    await fetchTasks();
  }
}

// --- PROVIDER FINAL PARA LA LISTA (ACTUALIZADO) ---

final taskListProvider =
    StateNotifierProvider<TaskListNotifier, TaskListState>((ref) {
  return TaskListNotifier(
    getAllTasks: ref.watch(getAllTasksUseCaseProvider),
    searchTasks: ref.watch(searchTasksUseCaseProvider),
    // --- 4. INYECTA EL LOCAL DATASOURCE ---
    localDataSource: ref.watch(localDataSourceProvider), 
  );
});
