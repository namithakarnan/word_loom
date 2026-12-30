import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_loom/core/notifications/notification_service.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/settings_repository.dart';
import '../providers/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(reminderSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load your settings.'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(reminderSettingsProvider);
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (settings) => _SettingsContent(settings: settings),
      ),
    );
  }
}

class _SettingsContent extends ConsumerStatefulWidget {
  final ReminderSettings settings;

  const _SettingsContent({required this.settings});

  @override
  ConsumerState<_SettingsContent> createState() => _SettingsContentState();
}

class _SettingsContentState extends ConsumerState<_SettingsContent> {
  late ReminderSettings _settings;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _settings = widget.settings;
  }

  @override
  void didUpdateWidget(covariant _SettingsContent oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.settings != widget.settings) {
      _settings = widget.settings;
    }
  }

  Future<void> _saveSettings(ReminderSettings updatedSettings) async {
    final previousSettings = _settings;

    setState(() {
      _settings = updatedSettings;
      _isSaving = true;
    });

    try {
      await ref
          .read(settingsRepositoryProvider)
          .saveReminderSettings(updatedSettings);
      final notificationService = NotificationService.instance;

      if (updatedSettings.revisionEnabled || updatedSettings.newWordEnabled) {
        await notificationService.requestPermissions();
      }

      await notificationService.syncSettings(updatedSettings);

      // ref.invalidate(reminderSettingsProvider);

      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Settings saved.')));
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _settings = previousSettings;
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save settings. Please try again.'),
        ),
      );
    }
  }

  Future<void> _selectTime({
    required int currentMinutes,
    required ValueChanged<int> onSelected,
  }) async {
    final initialTime = TimeOfDay(
      hour: currentMinutes ~/ 60,
      minute: currentMinutes % 60,
    );

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (selectedTime == null || !mounted) return;

    final minutes = selectedTime.hour * 60 + selectedTime.minute;
    onSelected(minutes);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      children: [
        const Text(
          'Build a daily habit',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Choose when WordLoom should remind you to learn and revise.',
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 28),

        _buildReminderCard(
          title: 'Revision reminder',
          description: 'A reminder to review words that are due.',
          icon: Icons.menu_book_outlined,
          enabled: _settings.revisionEnabled,
          minutes: _settings.revisionMinutes,
          onToggle: (enabled) {
            _saveSettings(_settings.copyWith(revisionEnabled: enabled));
          },
          onTimeTap: () {
            _selectTime(
              currentMinutes: _settings.revisionMinutes,
              onSelected: (minutes) {
                _saveSettings(_settings.copyWith(revisionMinutes: minutes));
              },
            );
          },
        ),

        const SizedBox(height: 16),

        _buildReminderCard(
          title: 'Daily new-word prompt',
          description: 'A reminder to add a new word to your collection.',
          icon: Icons.edit_note_outlined,
          enabled: _settings.newWordEnabled,
          minutes: _settings.newWordMinutes,
          onToggle: (enabled) {
            _saveSettings(_settings.copyWith(newWordEnabled: enabled));
          },
          onTimeTap: () {
            _selectTime(
              currentMinutes: _settings.newWordMinutes,
              onSelected: (minutes) {
                _saveSettings(_settings.copyWith(newWordMinutes: minutes));
              },
            );
          },
        ),

        const SizedBox(height: 20),

        if (_isSaving) const LinearProgressIndicator(color: AppTheme.primary),

        const SizedBox(height: 16),

        const Text(
          'Reminder permissions',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Notifications depend on your device settings and permission. '
          'You can continue using WordLoom even if notifications are disabled.',
          style: TextStyle(
            fontSize: 13,
            height: 1.6,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildReminderCard({
    required String title,
    required String description,
    required IconData icon,
    required bool enabled,
    required int minutes,
    required ValueChanged<bool> onToggle,
    required VoidCallback onTimeTap,
  }) {
    final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.sand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.sage,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppTheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              Switch(
                value: enabled,
                activeThumbColor: AppTheme.primary,
                onChanged: _isSaving ? null : onToggle,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: _isSaving ? null : onTimeTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule, color: AppTheme.primary),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Reminder time',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    time.format(context),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    color: AppTheme.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
