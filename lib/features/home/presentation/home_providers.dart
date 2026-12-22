import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_loom/core/datatbase/app_database.dart';

import '../data/home_stats_repository.dart';

final homeStatsRepositoryProvider = Provider<HomeStatsRepository>((ref) {
  return HomeStatsRepository(appDatabase: AppDatabase.instance);
});

final homeStatsProvider = FutureProvider<HomeStats>((ref) {
  return ref.watch(homeStatsRepositoryProvider).getStats();
});
