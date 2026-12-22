import '../entities/vocabulary_word.dart';
import '../repositories/vocabulary_repository.dart';

class GetVocabularyWordById {
  final VocabularyRepository repository;

  GetVocabularyWordById(this.repository);

  Future<VocabularyWord?> call(int id) {
    return repository.getWordById(id);
  }
}
