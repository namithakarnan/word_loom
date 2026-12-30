import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_loom/core/datatbase/app_database.dart';
import 'package:word_loom/features/revision/domain/entities/revision_stats.dart';

import '../../../vocabulary/domain/entities/vocabulary_word.dart';
import '../../data/repositories/revision_repository_impl.dart';
import '../../domain/repositories/revision_repository.dart';
import '../../domain/usecases/record_revision.dart';

final revisionRepositoryProvider = Provider<RevisionRepository>((ref) {
  return RevisionRepositoryImpl(AppDatabase.instance);
});

final recordRevisionProvider = Provider<RecordRevision>((ref) {
  return RecordRevision(ref.watch(revisionRepositoryProvider));
});

final dueWordsProvider = FutureProvider<List<VocabularyWord>>((ref) {
  return ref.watch(revisionRepositoryProvider).getDueWords();
});

final todayRevisionStatsProvider = FutureProvider<RevisionStats>((ref) {
  return ref.watch(revisionRepositoryProvider).getTodayStats();
});
