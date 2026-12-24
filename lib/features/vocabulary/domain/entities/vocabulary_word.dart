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

  factory VocabularyWord.fromMap(Map<String, dynamic> map) {
    return VocabularyWord(
      id: map['id'] as int?,
      word: map['word'] as String,
      normalizedWord: map['normalized_word'] as String,
      meaning: map['meaning'] as String,
      example: map['example'] as String,
      dateAdded: DateTime.fromMillisecondsSinceEpoch(map['date_added'] as int),
      nextReviewAt: map['next_review_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['next_review_at'] as int),
      intervalStage: map['interval_stage'] as int? ?? 0,
      mastered: (map['mastered'] as int? ?? 0) == 1,
      lastReviewedAt: map['last_reviewed_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['last_reviewed_at'] as int),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }
}
