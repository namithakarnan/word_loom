import 'package:sqflite/sqflite.dart';
import 'package:word_loom/core/datatbase/app_database.dart';

class ReminderSettings {
  final bool revisionEnabled;
  final int revisionMinutes;
  final bool newWordEnabled;
  final int newWordMinutes;

  const ReminderSettings({
    required this.revisionEnabled,
    required this.revisionMinutes,
    required this.newWordEnabled,
    required this.newWordMinutes,
  });

  ReminderSettings copyWith({
    bool? revisionEnabled,
    int? revisionMinutes,
    bool? newWordEnabled,
    int? newWordMinutes,
  }) {
    return ReminderSettings(
      revisionEnabled: revisionEnabled ?? this.revisionEnabled,
      revisionMinutes: revisionMinutes ?? this.revisionMinutes,
      newWordEnabled: newWordEnabled ?? this.newWordEnabled,
      newWordMinutes: newWordMinutes ?? this.newWordMinutes,
    );
  }
}

class SettingsRepository {
  final AppDatabase appDatabase;

  SettingsRepository({required this.appDatabase});

  Future<ReminderSettings> getReminderSettings() async {
    final db = await appDatabase.database;

    final rows = await db.query('app_settings');

    final values = <String, String>{
      for (final row in rows) row['key'] as String: row['value'] as String,
    };

    return ReminderSettings(
      revisionEnabled: values['revision_reminder_enabled'] != 'false',
      revisionMinutes:
          int.tryParse(values['revision_reminder_minutes'] ?? '') ?? 1200,
      newWordEnabled: values['new_word_reminder_enabled'] != 'false',
      newWordMinutes:
          int.tryParse(values['new_word_reminder_minutes'] ?? '') ?? 1080,
    );
  }

  Future<void> saveReminderSettings(ReminderSettings settings) async {
    final db = await appDatabase.database;
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.transaction((txn) async {
      await _saveValue(
        txn,
        'revision_reminder_enabled',
        settings.revisionEnabled.toString(),
        now,
      );

      await _saveValue(
        txn,
        'revision_reminder_minutes',
        settings.revisionMinutes.toString(),
        now,
      );

      await _saveValue(
        txn,
        'new_word_reminder_enabled',
        settings.newWordEnabled.toString(),
        now,
      );

      await _saveValue(
        txn,
        'new_word_reminder_minutes',
        settings.newWordMinutes.toString(),
        now,
      );
    });
  }

  Future<void> _saveValue(
    Transaction txn,
    String key,
    String value,
    int updatedAt,
  ) async {
    await txn.insert('app_settings', {
      'key': key,
      'value': value,
      'updated_at': updatedAt,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
