// This connects the domain contract to the SQLite data source.

import '../../domain/entities/vocabulary_word.dart';
import '../../domain/repositories/vocabulary_repository.dart';
import '../datasources/vocabulary_local_data_source.dart';
import '../models/vocabulary_word_model.dart';

class VocabularyRepositoryImpl implements VocabularyRepository {
  final VocabularyLocalDataSource localDataSource;

  VocabularyRepositoryImpl({required this.localDataSource});

  @override
  Future<int> addWord(VocabularyWord word) {
    final model = VocabularyWordModel.fromEntity(word);
    return localDataSource.addWord(model);
  }

  @override
  Future<List<VocabularyWord>> getAllWords() {
    return localDataSource.getAllWords();
  }

  @override
  Future<List<VocabularyWord>> searchWords(String query) {
    return localDataSource.searchWords(query);
  }

  @override
  Future<VocabularyWord?> getWordById(int id) {
    return localDataSource.getWordById(id);
  }

  @override
  Future<void> updateWord(VocabularyWord word) async {
    final model = VocabularyWordModel.fromEntity(word);
    await localDataSource.updateWord(model);
  }

  @override
  Future<void> deleteWord(int id) {
    return localDataSource.deleteWord(id);
  }
}
