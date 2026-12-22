// The model translates between Dart objects and SQLite map data.

import '../../domain/entities/vocabulary_word.dart';

class VocabularyWordModel extends VocabularyWord {
  const VocabularyWordModel({
    super.id,
    required super.word,
    required super.normalizedWord,
    required super.meaning,
    required super.example,
    required super.dateAdded,
    super.nextReviewAt,
    super.intervalStage = 0,
    super.mastered = false,
    super.lastReviewedAt,
    required super.createdAt,
    required super.updatedAt,
  });

  factory VocabularyWordModel.fromMap(Map<String, Object?> map) {
    return VocabularyWordModel(
      id: map['id'] as int?,
      word: map['word'] as String,
      normalizedWord: map['normalized_word'] as String,
      meaning: map['meaning'] as String,
      example: map['example'] as String,
      dateAdded: DateTime.fromMillisecondsSinceEpoch(map['date_added'] as int),
      nextReviewAt: map['next_review_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['next_review_at'] as int),
      intervalStage: map['interval_stage'] as int,
      mastered: (map['mastered'] as int) == 1,
      lastReviewedAt: map['last_reviewed_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(map['last_reviewed_at'] as int),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }

  factory VocabularyWordModel.fromEntity(VocabularyWord word) {
    return VocabularyWordModel(
      id: word.id,
      word: word.word,
      normalizedWord: word.normalizedWord,
      meaning: word.meaning,
      example: word.example,
      dateAdded: word.dateAdded,
      nextReviewAt: word.nextReviewAt,
      intervalStage: word.intervalStage,
      mastered: word.mastered,
      lastReviewedAt: word.lastReviewedAt,
      createdAt: word.createdAt,
      updatedAt: word.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'word': word,
      'normalized_word': normalizedWord,
      'meaning': meaning,
      'example': example,
      'date_added': dateAdded.millisecondsSinceEpoch,
      'next_review_at': nextReviewAt?.millisecondsSinceEpoch,
      'interval_stage': intervalStage,
      'mastered': mastered ? 1 : 0,
      'last_reviewed_at': lastReviewedAt?.millisecondsSinceEpoch,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }
}
