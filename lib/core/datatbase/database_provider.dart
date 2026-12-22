import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import 'app_database.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase.instance;
});

final databaseProvider = FutureProvider<Database>((ref) async {
  final appDatabase = ref.watch(appDatabaseProvider);
  return appDatabase.database;
});
