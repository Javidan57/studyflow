import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:studyflow/models/course.dart';
import 'package:studyflow/providers/course_provider.dart';
import 'package:studyflow/screens/courses/course_form_screen.dart';

import 'fakes/fake_course_service.dart';

void main() {
  testWidgets('Course form rejects a code that already exists',
      (tester) async {
    final service = FakeCourseService();
    final courses = CourseProvider(service);
    courses.updateUser('user1');
    service.controller.add([
      Course(id: '1', code: 'CS310', name: 'Mobile', color: Colors.indigo),
    ]);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: courses,
        child: const MaterialApp(home: CourseFormScreen()),
      ),
    );
    await tester.enterText(find.byType(TextFormField).first, 'cs310');
    await tester.enterText(find.byType(TextFormField).last, 'Another course');
    await tester.ensureVisible(find.text('Save course'));
    await tester.tap(find.text('Save course'));
    await tester.pump();

    expect(find.text('CS310 already exists'), findsOneWidget);
  });
}
