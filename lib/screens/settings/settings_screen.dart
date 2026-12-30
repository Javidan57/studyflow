import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_constants.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_dialogs.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _logOut() async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Log out?',
      message: 'You will return to the welcome screen.',
      confirmLabel: 'Log out',
    );
    if (!confirmed || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await context.read<AppAuthProvider>().signOut();
    navigator.popUntil((route) => route.isFirst);
    messenger.showSnackBar(
      const SnackBar(content: Text('You have been logged out.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          const _ProfileCard(),
          const SizedBox(height: AppSpacing.lg),
          const Text('FOCUS TIMER', style: AppTextStyles.label),
          const Text(
            'Saved on this device and restored when you reopen the app.',
            style: AppTextStyles.caption,
          ),
          _MinutesSlider(
            label: 'Focus length',
            value: settings.focusMinutes,
            min: AppConstants.minFocus,
            max: AppConstants.maxFocus,
            divisions: 11,
            onChanged: settings.setFocusMinutes,
          ),
          _MinutesSlider(
            label: 'Short break',
            value: settings.shortBreakMinutes,
            min: AppConstants.minShortBreak,
            max: AppConstants.maxShortBreak,
            divisions: 14,
            onChanged: settings.setShortBreakMinutes,
          ),
          _MinutesSlider(
            label: 'Long break',
            value: settings.longBreakMinutes,
            min: AppConstants.minLongBreak,
            max: AppConstants.maxLongBreak,
            divisions: 5,
            onChanged: settings.setLongBreakMinutes,
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('NOTIFICATIONS', style: AppTextStyles.label),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Deadline reminders'),
            subtitle: const Text('One day before a task is due'),
            value: settings.deadlineReminders,
            onChanged: settings.setDeadlineReminders,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Timer end alert'),
            subtitle: const Text('When a focus session or break ends'),
            value: settings.timerAlerts,
            onChanged: settings.setTimerAlerts,
          ),
          const SizedBox(height: AppSpacing.lg),
          SecondaryButton(
            label: 'Log out',
            icon: Icons.logout,
            color: AppColors.danger,
            onPressed: _logOut,
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipOval(
            child: Image.network(
              AppConstants.avatarUrl,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 64,
                  height: 64,
                  color: AppColors.primaryLight,
                  child: const Icon(Icons.person, color: AppColors.primary),
                );
              },
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  auth.fullName,
                  style: AppTextStyles.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  auth.email,
                  style: AppTextStyles.bodyMuted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MinutesSlider extends StatelessWidget {
  const _MinutesSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int divisions;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Row(
            children: [
              Expanded(child: Text(label, style: AppTextStyles.body)),
              Text('$value min', style: AppTextStyles.cardTitle),
            ],
          ),
        ),
        Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: divisions,
          label: '$value min',
          onChanged: (newValue) => onChanged(newValue.round()),
        ),
      ],
    );
  }
}
