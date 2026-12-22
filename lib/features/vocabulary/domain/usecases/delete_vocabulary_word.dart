import '../repositories/vocabulary_repository.dart';

class DeleteVocabularyWord {
  final VocabularyRepository repository;

  DeleteVocabularyWord(this.repository);

  Future<void> call(int id) {
    return repository.deleteWord(id);
  }
}
