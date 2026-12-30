import 'package:word_loom/features/revision/domain/entities/revision_stats.dart';

import '../../../vocabulary/domain/entities/vocabulary_word.dart';

abstract class RevisionRepository {
  /// Returns all unmastered words due on or before today.
  Future<List<VocabularyWord>> getDueWords();

  /// Records a review and updates the word's schedule.
  // Future<void> recordReview({required int wordId, required bool remembered});

  Future<void> markRemembered(VocabularyWord word);

  Future<void> markForgotten(VocabularyWord word);
  Future<RevisionStats> getTodayStats();
}

// abstract class RevisionRepository {
//   Future<List<RevisionWord>> getDueWords();

//   Future<void> markRemembered(RevisionWord word);

//   Future<void> markForgotten(RevisionWord word);
// }
