import '../../../vocabulary/domain/entities/vocabulary_word.dart';

abstract class RevisionRepository {
  /// Returns all unmastered words due on or before today.
  Future<List<VocabularyWord>> getDueWords();

  /// Records a review and updates the word's schedule.
  Future<void> recordReview({required int wordId, required bool remembered});
}
