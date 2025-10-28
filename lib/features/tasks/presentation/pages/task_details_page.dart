import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/tasks_provider.dart';

class TaskDetailsPage extends ConsumerStatefulWidget {
  const TaskDetailsPage({super.key, required this.taskId});

  // ¡Este ID ahora es real y viene de la lista!
  final int taskId;

  @override
  ConsumerState<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends ConsumerState<TaskDetailsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Usamos el taskId real para buscar la tarea
      ref.read(tasksProvider.notifier).fetchTaskDetails(widget.taskId);
    });
  }

  // Método para manejar el borrado
  void _handleDelete(BuildContext context) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Borrar Tarea'),
        content: const Text('¿Estás seguro de que quieres borrar esta tarea?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Borrar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await ref.read(tasksProvider.notifier).deleteTask(widget.taskId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🗑️ Tarea borrada exitosamente'),
            backgroundColor: Colors.blue,
          ),
        );
        Navigator.pop(context);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final tasksState = ref.watch(tasksProvider);
    final task = tasksState.task;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (tasksState.isLoading)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          if (task != null && !tasksState.isLoading)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _handleDelete(context),
            ),
        ],
      ),
      body: Center(
        child: (tasksState.isLoading && task == null)
            ? const CircularProgressIndicator()

            : (tasksState.error != null && task == null)
                ? Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      '❌ Error al cargar la tarea:\n${tasksState.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  )

                : (task != null)
                    ? Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),

                            GestureDetector(
                              onTap: () {
                                if (tasksState.isLoading) return; 
                                ref.read(tasksProvider.notifier).toggleTaskCompletion(task);
                              },
                              child: Chip(
                                label: Text(
                                  task.completed ? 'Completada' : 'Pendiente',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                backgroundColor:
                                    task.completed ? Colors.green : Colors.orange,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                            ),

                            const Divider(height: 32),
                            Text(
                              task.description,
                              style: textTheme.bodyLarge?.copyWith(fontSize: 16),
                            ),

                            if (tasksState.error != null && task != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 24),
                                child: Text(
                                  'Error al actualizar: ${tasksState.error}',
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                          ],
                        ),
                      )
                      
                      : const Text('No hay detalles de tarea para mostrar.'),
      ),
    );
  }
}
