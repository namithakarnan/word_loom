import '../entities/vocabulary_word.dart';
import '../repositories/vocabulary_repository.dart';

class GetAllVocabularyWords {
  final VocabularyRepository repository;

  GetAllVocabularyWords(this.repository);

  Future<List<VocabularyWord>> call() {
    return repository.getAllWords();
  }
}
