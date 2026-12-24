import '../repositories/revision_repository.dart';
import '../../../vocabulary/domain/entities/vocabulary_word.dart';

class RecordRevision {
  const RecordRevision(this._repository);

  final RevisionRepository _repository;

  Future<void> markRemembered(VocabularyWord word) {
    return _repository.markRemembered(word);
  }

  Future<void> markForgotten(VocabularyWord word) {
    return _repository.markForgotten(word);
  }
}
