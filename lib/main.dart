import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_loom/core/datatbase/app_database.dart';
import 'app/app.dart';
import 'core/notifications/notification_service.dart';
import 'features/settings/data/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Launch the app even if notification initialization fails.
  try {
    final notificationService = NotificationService.instance;
    await notificationService.initialize();

    final settingsRepository = SettingsRepository(
      appDatabase: AppDatabase.instance,
    );

    final settings = await settingsRepository.getReminderSettings();

    await notificationService.syncSettings(settings);
  } catch (error) {
    debugPrint('Could not initialize reminders: $error');
  }

  runApp(
    const ProviderScope(
      child: WordLoomApp(),
    ),
  );
}