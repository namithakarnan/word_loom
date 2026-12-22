import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_loom/core/datatbase/app_database.dart';

import '../../data/datasources/vocabulary_local_data_source.dart';
import '../../data/repositories/vocabulary_repository_impl.dart';
import '../../domain/repositories/vocabulary_repository.dart';

final vocabularyLocalDataSourceProvider = Provider<VocabularyLocalDataSource>((
  ref,
) {
  return VocabularyLocalDataSource(appDatabase: AppDatabase.instance);
});

final vocabularyRepositoryProvider = Provider<VocabularyRepository>((ref) {
  return VocabularyRepositoryImpl(
    localDataSource: ref.watch(vocabularyLocalDataSourceProvider),
  );
});
