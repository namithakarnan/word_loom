import '../repositories/revision_repository.dart';

class RecordRevision {
  final RevisionRepository repository;

  RecordRevision(this.repository);

  Future<void> call({required int wordId, required bool remembered}) {
    return repository.recordReview(wordId: wordId, remembered: remembered);
  }
}
