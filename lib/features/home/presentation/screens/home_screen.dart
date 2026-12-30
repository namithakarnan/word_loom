import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_loom/features/home/data/home_stats_repository.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../revision/presentation/screens/revision_screen.dart';
import '../../../vocabulary/presentation/screens/add_word_screen.dart';
import '../home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(homeStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'WordLoom',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        // actions: [
        //   IconButton(
        //     tooltip: 'Refresh',
        //     onPressed: () => ref.invalidate(homeStatsProvider),
        //     icon: const Icon(Icons.refresh),
        //   ),
        // ],
      ),
      body: SafeArea(
        child: statsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _buildError(context, ref),
          data: (stats) => _buildDashboard(context, ref, stats),
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, WidgetRef ref, HomeStats stats) {
    final progressPercent = (stats.dailyGoalProgress * 100).round();

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(homeStatsProvider);
        await ref.read(homeStatsProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        children: [
          const Text(
            'A little progress, every day.',
            style: TextStyle(fontSize: 16, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),

          _buildStreakCard(stats),
          const SizedBox(height: 16),

          _buildTotalWordsCard(stats),
          const SizedBox(height: 16),

          _buildDailyGoalCard(stats, progressPercent),
          const SizedBox(height: 28),

          const Text(
            'Make today count',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),

          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const AddWordScreen()));

              ref.invalidate(homeStatsProvider);
            },
            icon: const Icon(Icons.add),
            label: const Text('Add New Word'),
          ),
          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () async {
              await Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const RevisionScreen()));

              ref.invalidate(homeStatsProvider);
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 54),
              foregroundColor: AppTheme.primary,
              side: const BorderSide(color: AppTheme.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.menu_book_outlined),
            label: const Text('Start Revision'),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard(HomeStats stats) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.local_fire_department_outlined,
                color: Colors.white,
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                'Learning streak',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${stats.currentStreak}',
                style: const TextStyle(
                  fontSize: 42,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Text(
                  'days',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final isActive = stats.lastSevenDays[index];

              return Column(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive
                          ? AppTheme.sage
                          : Colors.white.withValues(alpha: 0.16),
                    ),
                    child: isActive
                        ? const Icon(
                            Icons.check,
                            size: 18,
                            color: AppTheme.primary,
                          )
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _weekdayLabel(index),
                    style: const TextStyle(fontSize: 11, color: Colors.white),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  String _weekdayLabel(int index) {
    final today = DateTime.now();
    final date = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: 6 - index));

    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return labels[date.weekday - 1];
  }

  Widget _buildTotalWordsCard(HomeStats stats) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.sand),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.sage,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.library_books_outlined,
              color: AppTheme.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Saved words',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Your personal vocabulary collection',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          Text(
            '${stats.totalWords}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyGoalCard(HomeStats stats, int progressPercent) {
    final allCaughtUp = stats.wordsDueToday == 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.sand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daily review goal',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              Text(
                '$progressPercent%',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            allCaughtUp
                ? "You're all caught up!"
                : '${stats.wordsReviewedToday} of '
                      '${stats.wordsDueToday} words reviewed',
            style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: stats.dailyGoalProgress,
              minHeight: 10,
              backgroundColor: AppTheme.sage,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Could not load your progress.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.invalidate(homeStatsProvider),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
