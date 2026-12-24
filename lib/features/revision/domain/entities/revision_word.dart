class RevisionWord {
  const RevisionWord({
    required this.id,
    required this.word,
    required this.meaning,
    required this.example,
    required this.intervalStage,
    required this.mastered,
  });

  final int id;
  final String word;
  final String meaning;
  final String example;
  final int intervalStage;
  final bool mastered;

  factory RevisionWord.fromMap(Map<String, dynamic> map) {
    return RevisionWord(
      id: map['id'] as int,
      word: map['word'] as String,
      meaning: map['meaning'] as String,
      example: map['example'] as String? ?? '',
      intervalStage: map['interval_stage'] as int? ?? 0,
      mastered: (map['mastered'] as int? ?? 0) == 1,
    );
  }
}
