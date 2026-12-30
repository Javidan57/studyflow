import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/state_views.dart';
import '../shell/main_shell.dart';
import 'welcome_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final settingsLoaded = context.watch<SettingsProvider>().isLoaded;
    if (auth.isInitializing || !settingsLoaded) {
      return const Scaffold(
        body: LoadingView(message: 'Starting StudyFlow...'),
      );
    }
    if (!auth.isSignedIn) {
      return const WelcomeScreen();
    }
    return MainShell(key: ValueKey(auth.uid));
  }
}
