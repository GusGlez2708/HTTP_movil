import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/features/tasks/presentation/pages/create_task_page.dart';
import 'package:smart_task_manager/features/tasks/presentation/pages/task_details_page.dart';
// Correct provider for the list
import 'package:smart_task_manager/features/tasks/presentation/providers/task_list_provider.dart';
// Import detail provider to invalidate on refresh
import 'package:smart_task_manager/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:smart_task_manager/features/tasks/presentation/widgets/task_card.dart';
import 'package:smart_task_manager/features/tasks/presentation/widgets/task_search_bar.dart';

class TaskListPage extends ConsumerStatefulWidget {
  const TaskListPage({super.key});

  @override
  ConsumerState<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends ConsumerState<TaskListPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Add listener to scroll controller for pagination
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    // Clean up the scroll controller
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  // --- Pagination Logic ---
  void _onScroll() {
    // If not near the bottom, do nothing
    if (!_isBottom) return;
    // Otherwise, fetch the next page of tasks
    ref.read(taskListProvider.notifier).fetchTasks();
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    // Trigger loading when 90% scrolled
    return currentScroll >= (maxScroll * 0.9);
  }

  // --- Build Method ---
  @override
  Widget build(BuildContext context) {
    // Watch the state of the task list provider
    final state = ref.watch(taskListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Task Manager'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        // Add the search bar below the AppBar
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight),
          child: TaskSearchBar(),
        ),
      ),
      body: RefreshIndicator(
        // Handle pull-to-refresh
        onRefresh: () async {
          // Invalidate the detail provider cache (if needed)
          ref.invalidate(tasksProvider);
          // Call the refresh method on the list notifier
          await ref.read(taskListProvider.notifier).refresh();
        },
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // --- Handling Initial Load, Empty, and Error States ---
            SliverToBoxAdapter(
              child: _buildListStateIndicator(state),
            ),
            // --- The List Itself ---
            SliverList.builder(
              itemCount: state.tasks.length,
              itemBuilder: (context, index) {
                final task = state.tasks[index];
                return TaskCard(
                  task: task,
                  onTap: () {
                    // Navigate to TaskDetailsPage with the real task ID
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TaskDetailsPage(taskId: task.id!),
                      ),
                    ).then((_) {
                      // After returning from details, refresh the list
                      // in case the task was updated or deleted
                      ref.read(taskListProvider.notifier).refresh();
                    });
                  },
                );
              },
            ),
            // --- Loading Indicator at the Bottom ---
            SliverToBoxAdapter(
              child: _buildBottomLoadingIndicator(state),
            ),
          ],
        ),
      ),
      // --- Floating Action Button to Create New Task ---
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateTaskPage()),
          ).then((_) {
            // After returning from create page, refresh the list
            ref.read(taskListProvider.notifier).refresh();
          });
        },
        label: const Text('Nueva Tarea'),
        icon: const Icon(Icons.add),
        backgroundColor: const Color(0xFF667eea),
        foregroundColor: Colors.white,
      ),
    );
  }

  // Helper widget for initial/error/empty states
  Widget? _buildListStateIndicator(TaskListState state) {
    if (state.status == TaskListStatus.initial) {
      // Show centered spinner on initial load
      return const Center(
          child: Padding(
        padding: EdgeInsets.all(20.0),
        child: CircularProgressIndicator(),
      ));
    } else if (state.status == TaskListStatus.failure && state.tasks.isEmpty) {
      // Show error message if fetch failed and list is empty
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Text('Error al cargar: ${state.errorMessage}',
            style: const TextStyle(color: Colors.red)),
      ));
    } else if (state.status == TaskListStatus.success && state.tasks.isEmpty) {
      // Show message if fetch succeeded but no tasks were found
      return const Center(
          child: Padding(
        padding: EdgeInsets.all(20.0),
        child: Text('No se encontraron tareas'),
      ));
    }
    // Otherwise, show nothing (list will be displayed)
    return null;
  }

  // Helper widget for the loading indicator at the list bottom
  Widget? _buildBottomLoadingIndicator(TaskListState state) {
    // Show only if loading the next page (not initial load) and not reached max
    if (state.status == TaskListStatus.loading &&
        state.tasks.isNotEmpty &&
        !state.hasReachedMax) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: CircularProgressIndicator(),
        ),
      );
    }
    // Otherwise, show nothing
    return null;
  }
}