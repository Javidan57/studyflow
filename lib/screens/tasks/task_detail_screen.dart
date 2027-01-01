import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/task.dart';
import '../../providers/course_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_constants.dart';
import '../../utils/date_formatter.dart';
import '../../utils/text_format.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/course_chip.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/priority_badge.dart';
import '../focus/focus_screen.dart';
import 'task_form_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, required this.task});

  final Task task;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  bool _isDeleting = false;

  void _edit(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => TaskFormScreen(task: task),
      ),
    );
  }

  Future<void> _delete(Task task) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Delete task?',
      message: '"${task.title}" will be removed. This cannot be undone.',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _isDeleting = true;
    });
    final bool synced;
    try {
      synced = await context.read<TaskProvider>().deleteTask(task);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
      });
      AppDialogs.snack(context, 'Could not delete the task. Try again.');
      return;
    }
    if (!mounted) return;
    AppDialogs.snack(
      context,
      synced ? 'Task deleted' : AppConstants.savedOffline,
    );
    Navigator.pop(context);
  }

  Future<void> _toggleDone(Task task) async {
    final isDone = !task.isDone;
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

  void _focus(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => FocusScreen(linkedTask: task),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final latest = taskProvider.findById(widget.task.id);
    if (latest == null && !taskProvider.isLoading && !_isDeleting) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task details')),
        body: const EmptyState(
          icon: Icons.search_off,
          message: 'This task no longer exists.',
        ),
      );
    }
    final task = latest ?? widget.task;
    final course = context.watch<CourseProvider>().findById(task.courseId);
    final sessions = context.watch<SessionProvider>().forTask(task.id);
    final minutes = sessions.fold<int>(0, (sum, s) => sum + s.minutes);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task details'),
        actions: [
          IconButton(
            tooltip: 'Edit task',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _edit(task),
          ),
          IconButton(
            tooltip: 'Delete task',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(task),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: CourseChip(course: course),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(task.title, style: AppTextStyles.heading),
              const SizedBox(height: AppSpacing.md),
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'Due',
                child: Text(
                  '${DateFormatter.fullDate(task.dueDate)} · '
                  '${DateFormatter.time(task.dueDate)}',
                  style: AppTextStyles.cardTitle,
                ),
              ),
              _InfoRow(
                icon: Icons.flag_outlined,
                label: 'Priority',
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: PriorityBadge(priority: task.priority),
                ),
              ),
              _InfoRow(
                icon: Icons.check_circle_outline,
                label: 'Status',
                child: Text(
                  task.isDone ? 'Completed' : 'Pending',
                  style: AppTextStyles.cardTitle.copyWith(
                    color: task.isDone ? AppColors.success : AppColors.warning,
                  ),
                ),
              ),
              _InfoRow(
                icon: Icons.notifications_outlined,
                label: 'Reminder',
                child: Text(
                  task.remindDayBefore ? 'One day before' : 'Off',
                  style: AppTextStyles.cardTitle,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('NOTES', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.xs),
              Text(
                task.notes.isEmpty ? 'No notes added.' : task.notes,
                style: task.notes.isEmpty
                    ? AppTextStyles.bodyMuted
                    : AppTextStyles.body,
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: task.isDone ? 'Mark as pending' : 'Mark as completed',
                icon: task.isDone ? Icons.undo : Icons.check,
                onPressed: () => _toggleDone(task),
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                label: 'Focus on this task',
                icon: Icons.timer_outlined,
                onPressed: () => _focus(task),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${TextFormat.count(sessions.length, 'focus session')} on this task · '
                '${DateFormatter.duration(minutes)}',
                style: AppTextStyles.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.child,
  });

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          SizedBox(
            width: 76,
            child: Text(label, style: AppTextStyles.bodyMuted),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
