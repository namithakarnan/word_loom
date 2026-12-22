import '../entities/vocabulary_word.dart';
import '../repositories/vocabulary_repository.dart';

class AddVocabularyWord {
  final VocabularyRepository repository;

  AddVocabularyWord(this.repository);

  Future<int> call({
    required String word,
    required String meaning,
    required String example,
  }) async {
    final cleanedWord = word.trim();
    final cleanedMeaning = meaning.trim();
    final cleanedExample = example.trim();

    if (cleanedWord.isEmpty ||
        cleanedMeaning.isEmpty ||
        cleanedExample.isEmpty) {
      throw ArgumentError('Word, meaning, and example are required.');
    }

    final now = DateTime.now();
    final nextReview = DateTime(now.year, now.month, now.day + 1);

    final vocabularyWord = VocabularyWord(
      word: cleanedWord,
      normalizedWord: VocabularyWord.normalizeWord(cleanedWord),
      meaning: cleanedMeaning,
      example: cleanedExample,
      dateAdded: now,
      nextReviewAt: nextReview,
      intervalStage: 0,
      mastered: false,
      createdAt: now,
      updatedAt: now,
    );

    return repository.addWord(vocabularyWord);
  }
}
