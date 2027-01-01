import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/course.dart';
import '../../models/task.dart';
import '../../providers/course_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_constants.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';
import '../../widgets/session_tile.dart';
import '../../widgets/state_views.dart';
import '../../widgets/task_card.dart';
import '../tasks/task_detail_screen.dart';
import '../tasks/task_form_screen.dart';
import 'course_form_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({super.key, required this.course});

  final Course course;

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  bool _isDeleting = false;

  void _edit(Course course) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => CourseFormScreen(course: course),
      ),
    );
  }

  Future<void> _delete(Course course) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Delete ${course.code}?',
      message: 'This course and all of its tasks will be removed.',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _isDeleting = true;
    });
    final bool synced;
    try {
      synced = await context.read<CourseProvider>().deleteCourse(course);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
      });
      AppDialogs.snack(context, 'Could not delete ${course.code}. Try again.');
      return;
    }
    if (!mounted) return;
    AppDialogs.snack(
      context,
      synced ? '${course.code} deleted' : AppConstants.savedOffline,
    );
    Navigator.pop(context);
  }

  void _openTask(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => TaskDetailScreen(task: task),
      ),
    );
  }

  void _addTask(Course course) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => TaskFormScreen(initialCourseId: course.id),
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

  @override
  Widget build(BuildContext context) {
    final courseProvider = context.watch<CourseProvider>();
    final latest = courseProvider.findById(widget.course.id);
    if (latest == null && !courseProvider.isLoading && !_isDeleting) {
      return Scaffold(
        appBar: AppBar(title: const Text('Course')),
        body: const EmptyState(
          icon: Icons.search_off,
          message: 'This course no longer exists.',
        ),
      );
    }
    final course = latest ?? widget.course;
    final taskProvider = context.watch<TaskProvider>();
    final sessionProvider = context.watch<SessionProvider>();
    final tasks = taskProvider.forCourse(course.id);
    final pending = tasks.where((task) => !task.isDone).length;
    final sessions = sessionProvider.forCourse(course.id).take(3).toList();
    final studied = sessionProvider.minutesForCourse(course.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(course.code),
        actions: [
          IconButton(
            tooltip: 'Edit course',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _edit(course),
          ),
          IconButton(
            tooltip: 'Delete course',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(course),
          ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(height: 12, color: course.color),
                Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(course.name, style: AppTextStyles.title),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          _Stat(value: '${tasks.length}', label: 'Tasks'),
                          _Stat(value: '$pending', label: 'Pending'),
                          _Stat(
                            value: DateFormatter.duration(studied),
                            label: 'Studied',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionHeader(
            title: 'Tasks in this course',
            actionLabel: 'Add task',
            onAction: () => _addTask(course),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (taskProvider.isLoading)
            const LoadingView(message: 'Loading tasks...')
          else if (taskProvider.error != null)
            ErrorView(message: taskProvider.error!, onRetry: taskProvider.retry)
          else if (tasks.isEmpty)
            const EmptyState(
              icon: Icons.task_alt,
              message: 'No tasks for this course yet.',
            )
          else
            for (final task in tasks)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: TaskCard(
                  key: ValueKey(task.id),
                  task: task,
                  onTap: () => _openTask(task),
                  onToggleDone: (value) => _toggleDone(task, value),
                ),
              ),
          const SizedBox(height: AppSpacing.md),
          const SectionHeader(title: 'Recent focus sessions'),
          if (sessionProvider.isLoading)
            const LoadingView(message: 'Loading sessions...')
          else if (sessionProvider.error != null)
            ErrorView(
              message: sessionProvider.error!,
              onRetry: sessionProvider.retry,
            )
          else if (sessions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Text(
                'No sessions recorded for this course.',
                style: AppTextStyles.bodyMuted,
              ),
            )
          else
            for (final session in sessions)
              SessionTile(session: session, showDate: true),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: AppTextStyles.heading),
          ),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
