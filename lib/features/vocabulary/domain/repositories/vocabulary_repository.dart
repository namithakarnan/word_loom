// The repository contract defines the operations the rest of the app can use without knowing how data is stored.import '../entities/vocabulary_word.dart';

import 'package:word_loom/features/vocabulary/domain/entities/vocabulary_word.dart';

abstract class VocabularyRepository {
  Future<int> addWord(VocabularyWord word);

  Future<List<VocabularyWord>> getAllWords();

  Future<List<VocabularyWord>> searchWords(String query);

  Future<VocabularyWord?> getWordById(int id);

  Future<void> updateWord(VocabularyWord word);

  Future<void> deleteWord(int id);
}
