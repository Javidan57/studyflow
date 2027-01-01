import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/course.dart';
import '../../models/task.dart';
import '../../providers/course_provider.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_constants.dart';
import '../../utils/text_format.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/state_views.dart';
import '../../widgets/task_card.dart';
import 'task_detail_screen.dart';
import 'task_form_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, required this.onSelectTab});

  final ValueChanged<int> onSelectTab;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  static const List<String> _statusFilters = ['All', 'Pending', 'Completed'];

  String _status = 'Pending';
  String? _courseId;

  List<Task> _visibleTasks(List<Task> tasks) {
    return tasks.where((task) {
      final statusMatches = _status == 'All' ||
          (_status == 'Pending' && !task.isDone) ||
          (_status == 'Completed' && task.isDone);
      final courseMatches = _courseId == null || task.courseId == _courseId;
      return statusMatches && courseMatches;
    }).toList();
  }

  void _addTask() {
    if (context.read<CourseProvider>().courses.isEmpty) {
      AppDialogs.snack(context, 'Add a course before creating tasks.');
      widget.onSelectTab(3);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (context) => const TaskFormScreen()),
    );
  }

  void _openTask(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => TaskDetailScreen(task: task),
      ),
    );
  }

  Future<void> _toggleDone(Task task, bool? value) async {
    final isDone = value ?? false;
    try {
      final synced = await context.read<TaskProvider>().setDone(task, isDone);
      if (!mounted) return;
      final message = isDone ? 'Marked as completed' : 'Marked as pending';
      AppDialogs.snack(context, synced ? message : AppConstants.savedOffline);
    } catch (_) {
      if (!mounted) return;
      AppDialogs.snack(context, 'Could not update the task. Try again.');
    }
  }

  Future<void> _deleteTask(Task task) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Delete task?',
      message: '"${task.title}" will be removed. This cannot be undone.',
    );
    if (!confirmed || !mounted) return;
    try {
      final synced = await context.read<TaskProvider>().deleteTask(task);
      if (!mounted) return;
      AppDialogs.snack(
        context,
        synced ? 'Task deleted' : AppConstants.savedOffline,
      );
    } catch (_) {
      if (!mounted) return;
      AppDialogs.snack(context, 'Could not delete the task. Try again.');
    }
  }

  Widget _buildList(TaskProvider taskProvider, List<Task> tasks) {
    if (taskProvider.isLoading) {
      return const LoadingView(message: 'Loading your tasks...');
    }
    if (taskProvider.error != null) {
      return ErrorView(
        message: taskProvider.error!,
        onRetry: taskProvider.retry,
      );
    }
    if (tasks.isEmpty) {
      return SingleChildScrollView(
        child: EmptyState(
          icon: Icons.task_alt,
          message: _status == 'Completed'
              ? 'No completed tasks yet.'
              : 'No tasks here. Tap + to add one.',
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        88,
      ),
      itemCount: tasks.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final task = tasks[index];
        return TaskCard(
          key: ValueKey(task.id),
          task: task,
          onTap: () => _openTask(task),
          onToggleDone: (value) => _toggleDone(task, value),
          onDelete: () => _deleteTask(task),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final List<Course> courses = context.watch<CourseProvider>().courses;
    if (_courseId != null && !courses.any((c) => c.id == _courseId)) {
      _courseId = null;
    }
    final tasks = _visibleTasks(taskProvider.tasks);

    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add task',
        onPressed: _addTask,
        child: const Icon(Icons.add),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final status in _statusFilters)
                      ChoiceChip(
                        label: Text(status),
                        selected: _status == status,
                        onSelected: (_) {
                          setState(() {
                            _status = status;
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: _courseId,
                      isExpanded: true,
                      icon: const Icon(Icons.filter_list),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All courses'),
                        ),
                        for (final course in courses)
                          DropdownMenuItem<String?>(
                            value: course.id,
                            child: Text(
                              '${course.code} · ${course.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _courseId = value;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${TextFormat.count(tasks.length, 'task')} · sorted by due date',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          Expanded(child: _buildList(taskProvider, tasks)),
        ],
      ),
    );
  }
}
