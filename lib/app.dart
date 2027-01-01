import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_routes.dart';
import 'providers/auth_provider.dart';
import 'providers/course_provider.dart';
import 'providers/session_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/sync_provider.dart';
import 'providers/task_provider.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'services/auth_service.dart';
import 'services/course_service.dart';
import 'services/notification_service.dart';
import 'services/session_service.dart';
import 'services/settings_service.dart';
import 'services/sync_service.dart';
import 'services/task_service.dart';
import 'theme/app_theme.dart';

class StudyFlowApp extends StatelessWidget {
  const StudyFlowApp({super.key, required this.notifications});

  final NotificationService notifications;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<NotificationService>.value(value: notifications),
        ChangeNotifierProvider(create: (_) => AppAuthProvider(AuthService())),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(SettingsService())..load(),
        ),
        ChangeNotifierProxyProvider<AppAuthProvider, CourseProvider>(
          create: (_) => CourseProvider(CourseService()),
          update: (_, auth, courses) => courses!..updateUser(auth.uid),
        ),
        ChangeNotifierProxyProvider<AppAuthProvider, TaskProvider>(
          create: (_) => TaskProvider(TaskService()),
          update: (_, auth, tasks) => tasks!..updateUser(auth.uid),
        ),
        ChangeNotifierProxyProvider<AppAuthProvider, SessionProvider>(
          create: (_) => SessionProvider(SessionService()),
          update: (_, auth, sessions) => sessions!..updateUser(auth.uid),
        ),
        ChangeNotifierProxyProvider<AppAuthProvider, SyncProvider>(
          create: (_) => SyncProvider(SyncService()),
          update: (_, auth, sync) => sync!..updateUser(auth.uid),
        ),
      ],
      child: MaterialApp(
        title: 'StudyFlow',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AuthGate(),
        routes: {
          AppRoutes.login: (context) => const LoginScreen(),
          AppRoutes.signup: (context) => const SignupScreen(),
          AppRoutes.settings: (context) => const SettingsScreen(),
        },
      ),
    );
  }
}
