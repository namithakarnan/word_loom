import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_loom/core/datatbase/app_database.dart';

import '../../data/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(appDatabase: AppDatabase.instance);
});

final reminderSettingsProvider = FutureProvider<ReminderSettings>((ref) {
  return ref.watch(settingsRepositoryProvider).getReminderSettings();
});
