// The entity represents a vocabulary word independently of SQLite or Flutter UI.

class VocabularyWord {
  final int? id;
  final String word;
  final String normalizedWord;
  final String meaning;
  final String example;

  final DateTime dateAdded;
  final DateTime? nextReviewAt;
  final int intervalStage;
  final bool mastered;
  final DateTime? lastReviewedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VocabularyWord({
    this.id,
    required this.word,
    required this.normalizedWord,
    required this.meaning,
    required this.example,
    required this.dateAdded,
    this.nextReviewAt,
    this.intervalStage = 0,
    this.mastered = false,
    this.lastReviewedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  static String normalizeWord(String word) {
    return word.trim().toLowerCase();
  }
}
