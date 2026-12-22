import '../entities/vocabulary_word.dart';
import '../repositories/vocabulary_repository.dart';

class UpdateVocabularyWord {
  final VocabularyRepository repository;

  UpdateVocabularyWord(this.repository);

  Future<void> call(VocabularyWord word) async {
    if (word.id == null) {
      throw ArgumentError('A saved word must have an ID before updating.');
    }

    final cleanedWord = word.word.trim();
    final cleanedMeaning = word.meaning.trim();
    final cleanedExample = word.example.trim();

    if (cleanedWord.isEmpty ||
        cleanedMeaning.isEmpty ||
        cleanedExample.isEmpty) {
      throw ArgumentError('Word, meaning, and example are required.');
    }

    final updatedWord = VocabularyWord(
      id: word.id,
      word: cleanedWord,
      normalizedWord: VocabularyWord.normalizeWord(cleanedWord),
      meaning: cleanedMeaning,
      example: cleanedExample,
      dateAdded: word.dateAdded,
      nextReviewAt: word.nextReviewAt,
      intervalStage: word.intervalStage,
      mastered: word.mastered,
      lastReviewedAt: word.lastReviewedAt,
      createdAt: word.createdAt,
      updatedAt: DateTime.now(),
    );

    await repository.updateWord(updatedWord);
  }
}
