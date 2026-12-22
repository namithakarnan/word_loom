import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:word_loom/core/datatbase/app_database.dart';

import '../../data/datasources/vocabulary_local_data_source.dart';
import '../../data/repositories/vocabulary_repository_impl.dart';
import '../../domain/entities/vocabulary_word.dart';
import '../../domain/repositories/vocabulary_repository.dart';
import '../../domain/usecases/add_vocabulary_word.dart';
import '../../domain/usecases/delete_vocabulary_word.dart';
import '../../domain/usecases/get_all_vocabulary_words.dart';
import '../../domain/usecases/search_vocabulary_words.dart';
import '../../domain/usecases/update_vocabulary_word.dart';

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

final addVocabularyWordProvider = Provider<AddVocabularyWord>((ref) {
  return AddVocabularyWord(ref.watch(vocabularyRepositoryProvider));
});

final getAllVocabularyWordsProvider = Provider<GetAllVocabularyWords>((ref) {
  return GetAllVocabularyWords(ref.watch(vocabularyRepositoryProvider));
});

final searchVocabularyWordsProvider = Provider<SearchVocabularyWords>((ref) {
  return SearchVocabularyWords(ref.watch(vocabularyRepositoryProvider));
});

final updateVocabularyWordProvider = Provider<UpdateVocabularyWord>((ref) {
  return UpdateVocabularyWord(ref.watch(vocabularyRepositoryProvider));
});

final deleteVocabularyWordProvider = Provider<DeleteVocabularyWord>((ref) {
  return DeleteVocabularyWord(ref.watch(vocabularyRepositoryProvider));
});

final vocabularyNotifierProvider =
    StateNotifierProvider<VocabularyNotifier, AsyncValue<List<VocabularyWord>>>(
      (ref) {
        return VocabularyNotifier(ref);
      },
    );

class VocabularyNotifier
    extends StateNotifier<AsyncValue<List<VocabularyWord>>> {
  final Ref _ref;
  String _currentQuery = '';

  VocabularyNotifier(this._ref) : super(const AsyncLoading()) {
    loadWords();
  }

  Future<void> loadWords() async {
    _currentQuery = '';
    await _refresh();
  }

  Future<void> searchWords(String query) async {
    _currentQuery = query.trim();
    await _refresh();
  }

  Future<void> addWord({
    required String word,
    required String meaning,
    required String example,
  }) async {
    await _ref.read(addVocabularyWordProvider)(
      word: word,
      meaning: meaning,
      example: example,
    );

    await _refresh();
  }

  Future<void> updateWord(VocabularyWord word) async {
    await _ref.read(updateVocabularyWordProvider)(word);
    await _refresh();
  }

  Future<void> deleteWord(int id) async {
    await _ref.read(deleteVocabularyWordProvider)(id);
    await _refresh();
  }

  Future<void> _refresh() async {
    final previousState = state;

    state = const AsyncLoading();

    try {
      final words = _currentQuery.isEmpty
          ? await _ref.read(getAllVocabularyWordsProvider)()
          : await _ref.read(searchVocabularyWordsProvider)(_currentQuery);

      state = AsyncData(words);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);

      // Keep previousState available for debugging if needed.
      // The UI can display the error and offer a retry.
      assert(previousState is AsyncValue<List<VocabularyWord>>);
    }
  }
}
