import '../entities/vocabulary_word.dart';
import '../repositories/vocabulary_repository.dart';

class SearchVocabularyWords {
  final VocabularyRepository repository;

  SearchVocabularyWords(this.repository);

  Future<List<VocabularyWord>> call(String query) {
    if (query.trim().isEmpty) {
      return repository.getAllWords();
    }

    return repository.searchWords(query.trim());
  }
}
