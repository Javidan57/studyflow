import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/course.dart';
import '../../providers/course_provider.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_constants.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/course_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/state_views.dart';
import 'course_detail_screen.dart';
import 'course_form_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key, required this.onSelectTab});

  final ValueChanged<int> onSelectTab;

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  void _addCourse() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (context) => const CourseFormScreen()),
    );
  }

  void _openCourse(Course course) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => CourseDetailScreen(course: course),
      ),
    );
  }

  Future<void> _deleteCourse(Course course) async {
    final taskCount = context.read<TaskProvider>().forCourse(course.id).length;
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Delete ${course.code}?',
      message: taskCount == 0
          ? 'This course will be removed.'
          : 'This course and its $taskCount tasks will be removed.',
    );
    if (!confirmed || !mounted) return;
    try {
      final synced = await context.read<CourseProvider>().deleteCourse(course);
      if (!mounted) return;
      AppDialogs.snack(
        context,
        synced ? '${course.code} deleted' : AppConstants.savedOffline,
      );
    } catch (_) {
      if (!mounted) return;
      AppDialogs.snack(context, 'Could not delete ${course.code}. Try again.');
    }
  }

  Widget _buildBody(CourseProvider courseProvider, TaskProvider taskProvider) {
    final courses = courseProvider.courses;
    if (courseProvider.isLoading) {
      return const LoadingView(message: 'Loading your courses...');
    }
    if (courseProvider.error != null) {
      return ErrorView(
        message: courseProvider.error!,
        onRetry: courseProvider.retry,
      );
    }
    if (courses.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: EmptyState(
            icon: Icons.menu_book_outlined,
            message: 'No courses yet. Add your first course to start '
                'planning tasks.',
            actionLabel: 'Add course',
            onAction: _addCourse,
          ),
        ),
      );
    }
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${courses.length} courses · '
                    '${taskProvider.pending.length} pending tasks',
                    style: AppTextStyles.bodyMuted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onSelectTab(1),
                  child: const Text('View tasks'),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            88,
          ),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 168,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final course = courses[index];
                return CourseCard(
                  key: ValueKey(course.id),
                  course: course,
                  pendingCount: taskProvider.pendingForCourse(course.id),
                  onTap: () => _openCourse(course),
                  onDelete: () => _deleteCourse(course),
                );
              },
              childCount: courses.length,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = context.watch<CourseProvider>();
    final taskProvider = context.watch<TaskProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add course',
        onPressed: _addCourse,
        child: const Icon(Icons.add),
      ),
      body: _buildBody(courseProvider, taskProvider),
    );
  }
}
