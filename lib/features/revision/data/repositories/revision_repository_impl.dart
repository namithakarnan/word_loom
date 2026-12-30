// import 'package:sqflite/sqflite.dart';
// import 'package:word_loom/core/datatbase/app_database.dart';

// import '../../../vocabulary/data/models/vocabulary_word_model.dart';
// import '../../../vocabulary/domain/entities/vocabulary_word.dart';

// import '../../domain/repositories/revision_repository.dart';

// class RevisionRepositoryImpl implements RevisionRepository {
//   final AppDatabase appDatabase;

//   RevisionRepositoryImpl({required this.appDatabase});

//   static const List<int> _intervals = [1, 3, 7, 10, 30];

//   DateTime _startOfToday() {
//     final now = DateTime.now();
//     return DateTime(now.year, now.month, now.day);
//   }

//   DateTime _startOfTomorrow() {
//     final today = _startOfToday();
//     return DateTime(today.year, today.month, today.day + 1);
//   }

//   DateTime _nextReviewDate(int days) {
//     final today = _startOfToday();
//     return DateTime(today.year, today.month, today.day + days);
//   }

//   @override
//   Future<List<VocabularyWord>> getDueWords() async {
//     final db = await appDatabase.database;
//     final tomorrow = _startOfTomorrow().millisecondsSinceEpoch;

//     final rows = await db.query(
//       'words',
//       where:
//           'mastered = ? AND next_review_at IS NOT NULL '
//           'AND next_review_at < ?',
//       whereArgs: [0, tomorrow],
//       orderBy: 'next_review_at ASC, id ASC',
//     );

//     return rows.map(VocabularyWordModel.fromMap).toList();
//   }

//   @override
//   Future<void> recordReview({
//     required int wordId,
//     required bool remembered,
//   }) async {
//     final db = await appDatabase.database;

//     await db.transaction((txn) async {
//       final rows = await txn.query(
//         'words',
//         where: 'id = ?',
//         whereArgs: [wordId],
//         limit: 1,
//       );

//       if (rows.isEmpty) {
//         throw StateError('The vocabulary word no longer exists.');
//       }

//       final word = VocabularyWordModel.fromMap(rows.first);

//       if (word.mastered) {
//         throw StateError('Mastered words cannot be automatically rescheduled.');
//       }

//       final now = DateTime.now();
//       final currentStage = word.intervalStage;

//       int nextStage = currentStage;
//       DateTime? nextReviewAt;
//       bool mastered = false;

//       if (!remembered) {
//         // Forgotten words restart from the first interval.
//         nextStage = 0;
//         nextReviewAt = _nextReviewDate(_intervals.first);
//       } else if (currentStage >= _intervals.length - 1) {
//         // Successfully remembered at the 30-day stage.
//         mastered = true;
//         nextReviewAt = null;
//       } else {
//         // Advance to the next interval.
//         nextStage = currentStage + 1;
//         nextReviewAt = _nextReviewDate(_intervals[nextStage]);
//       }

//       await txn.insert('revision_history', {
//         'word_id': wordId,
//         'reviewed_at': now.millisecondsSinceEpoch,
//         'outcome': remembered ? 'remembered' : 'forgot',
//         'interval_before_days': _intervals[currentStage],
//         'interval_after_days': mastered ? null : _intervals[nextStage],
//       });

//       await txn.update(
//         'words',
//         {
//           'interval_stage': nextStage,
//           'mastered': mastered ? 1 : 0,
//           'next_review_at': nextReviewAt?.millisecondsSinceEpoch,
//           'last_reviewed_at': now.millisecondsSinceEpoch,
//           'updated_at': now.millisecondsSinceEpoch,
//         },
//         where: 'id = ?',
//         whereArgs: [wordId],
//       );
//     });
//   }
// }

import 'package:sqflite/sqflite.dart';
import 'package:word_loom/core/datatbase/app_database.dart';
import 'package:word_loom/features/revision/domain/entities/revision_stats.dart';

import '../../../vocabulary/domain/entities/vocabulary_word.dart';
import '../../domain/repositories/revision_repository.dart';

class RevisionRepositoryImpl implements RevisionRepository {
  RevisionRepositoryImpl(this._appDatabase);

  final AppDatabase _appDatabase;

  static const List<int> _intervals = [1, 3, 7, 10, 30];

  int _now() => DateTime.now().millisecondsSinceEpoch;

  int _daysFromNow(int days) {
    return DateTime.now().add(Duration(days: days)).millisecondsSinceEpoch;
  }

  @override
  Future<List<VocabularyWord>> getDueWords() async {
    final db = await _appDatabase.database;
    final now = _now();

    final result = await db.query(
      'words',
      where: '''
        mastered = 0
        AND next_review_at IS NOT NULL
        AND next_review_at <= ?
      ''',
      whereArgs: [now],
      orderBy: 'next_review_at ASC',
    );

    return result.map(VocabularyWord.fromMap).toList();
  }

  @override
  Future<void> markRemembered(VocabularyWord word) async {
    final id = word.id;

    if (id == null) {
      throw ArgumentError('Cannot revise a word without an ID.');
    }

    final db = await _appDatabase.database;
    final now = _now();

    await db.transaction((txn) async {
      final nextStage = word.intervalStage + 1;
      final mastered = nextStage >= _intervals.length;

      // Stage 0 -> 1 day, stage 1 -> 3 days,
      // stage 2 -> 7 days, stage 3 -> 10 days.
      // Successful stage 4 completes the sequence.
      final int? nextReviewAt = mastered
          ? null
          : _daysFromNow(_intervals[nextStage]);

      await txn.update(
        'words',
        {
          'interval_stage': mastered ? 4 : nextStage,
          'mastered': mastered ? 1 : 0,
          'next_review_at': nextReviewAt,
          'last_reviewed_at': now,
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: [id],
      );

      await txn.insert('revision_history', {
        'word_id': id,
        'reviewed_at': now,
        'outcome': 'remembered',
        'interval_before_days':
            _intervals[word.intervalStage.clamp(0, _intervals.length - 1)],
        'interval_after_days': mastered ? null : _intervals[nextStage],
      });
    });
  }

  @override
  Future<void> markForgotten(VocabularyWord word) async {
    final id = word.id;

    if (id == null) {
      throw ArgumentError('Cannot revise a word without an ID.');
    }

    final db = await _appDatabase.database;
    final now = _now();
    final nextReviewAt = _daysFromNow(1);

    await db.transaction((txn) async {
      await txn.update(
        'words',
        {
          'interval_stage': 0,
          'mastered': 0,
          'next_review_at': nextReviewAt,
          'last_reviewed_at': now,
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: [id],
      );

      await txn.insert('revision_history', {
        'word_id': id,
        'reviewed_at': now,
        'outcome': 'forgot',
        'interval_before_days':
            _intervals[word.intervalStage.clamp(0, _intervals.length - 1)],
        'interval_after_days': 1,
      });
    });
  }

  @override
  Future<RevisionStats> getTodayStats() async {
    final db = await _appDatabase.database;

    final now = DateTime.now();
    final startOfDay = DateTime(
      now.year,
      now.month,
      now.day,
    ).millisecondsSinceEpoch;

    final startOfTomorrow = DateTime(
      now.year,
      now.month,
      now.day + 1,
    ).millisecondsSinceEpoch;

    final result = await db.rawQuery(
      '''
    SELECT
      SUM(CASE WHEN outcome = 'remembered' THEN 1 ELSE 0 END)
        AS remembered,
      SUM(CASE WHEN outcome IN ('forgot', 'forgotten')
        THEN 1 ELSE 0 END) AS forgotten
    FROM revision_history
    WHERE reviewed_at >= ?
      AND reviewed_at < ?
    ''',
      [startOfDay, startOfTomorrow],
    );

    final row = result.first;

    return RevisionStats(
      remembered: (row['remembered'] as int?) ?? 0,
      forgotten: (row['forgotten'] as int?) ?? 0,
    );
  }
}
