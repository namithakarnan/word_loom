import 'package:sqflite/sqflite.dart';
import 'package:word_loom/core/datatbase/app_database.dart';

class HomeStats {
  final int totalWords;
  final int wordsDueToday;
  final int wordsReviewedToday;
  final int currentStreak;
  final List<bool> lastSevenDays;

  const HomeStats({
    required this.totalWords,
    required this.wordsDueToday,
    required this.wordsReviewedToday,
    required this.currentStreak,
    required this.lastSevenDays,
  });

  double get dailyGoalProgress {
    return calculateDailyGoalProgress(
      wordsDueToday: wordsDueToday,
      wordsReviewedToday: wordsReviewedToday,
    );
  }
}

class HomeStatsRepository {
  final AppDatabase appDatabase;

  HomeStatsRepository({required this.appDatabase});

  Future<HomeStats> getStats() async {
    final db = await appDatabase.database;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    final todayStartMs = today.millisecondsSinceEpoch;
    final tomorrowStartMs = tomorrow.millisecondsSinceEpoch;

    final totalResult = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM words',
    );

    final totalWords = Sqflite.firstIntValue(totalResult) ?? 0;

    // Words that remain due, including overdue words.
    final dueResult = await db.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM words
      WHERE mastered = 0
        AND next_review_at IS NOT NULL
        AND next_review_at < ?
      ''',
      [tomorrowStartMs],
    );

    final currentlyDue = Sqflite.firstIntValue(dueResult) ?? 0;

    // Count distinct words reviewed today, regardless of outcome.
    final reviewedResult = await db.rawQuery(
      '''
      SELECT COUNT(DISTINCT word_id) AS total
      FROM revision_history
      WHERE reviewed_at >= ?
        AND reviewed_at < ?
      ''',
      [todayStartMs, tomorrowStartMs],
    );

    final reviewedToday = Sqflite.firstIntValue(reviewedResult) ?? 0;

    // A reviewed word may no longer be due because its schedule
    // was updated. Add today's distinct reviews back to the
    // current due count to estimate today's original workload.
    final wordsDueToday = currentlyDue + reviewedToday;

    final activityDates = await _getRecentActivityDates(db, today);

    final lastSevenDays = List<bool>.generate(7, (index) {
      final date = today.subtract(Duration(days: 6 - index));
      return activityDates.contains(_dateKey(date));
    });

    // The current streak ends today. If no qualifying activity
    // occurred today, the streak is zero.
    int currentStreak = 0;
    for (var offset = 0; offset < 7; offset++) {
      final date = today.subtract(Duration(days: offset));

      if (activityDates.contains(_dateKey(date))) {
        currentStreak++;
      } else {
        break;
      }
    }

    return HomeStats(
      totalWords: totalWords,
      wordsDueToday: wordsDueToday,
      wordsReviewedToday: reviewedToday,
      currentStreak: currentStreak,
      lastSevenDays: lastSevenDays,
    );
  }

  Future<Set<String>> _getRecentActivityDates(
    Database db,
    DateTime today,
  ) async {
    final startDate = today.subtract(const Duration(days: 6));
    final startMs = startDate.millisecondsSinceEpoch;
    final endMs = today.add(const Duration(days: 1)).millisecondsSinceEpoch;

    // Adding a word or reviewing a word qualifies as learning activity.
    final rows = await db.rawQuery(
      '''
      SELECT date_added AS activity_at
      FROM words
      WHERE date_added >= ? AND date_added < ?

      UNION ALL

      SELECT reviewed_at AS activity_at
      FROM revision_history
      WHERE reviewed_at >= ? AND reviewed_at < ?
      ''',
      [startMs, endMs, startMs, endMs],
    );

    return rows.map((row) {
      final timestamp = row['activity_at'] as int;
      final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return _dateKey(date);
    }).toSet();
  }

  String _dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}

double calculateDailyGoalProgress({
  required int wordsDueToday,
  required int wordsReviewedToday,
}) {
  if (wordsDueToday <= 0) {
    return 1.0;
  }

  return (wordsReviewedToday / wordsDueToday).clamp(0.0, 1.0).toDouble();
}
