// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:word_loom/features/home/presentation/home_providers.dart';

// import '../../../../app/theme/app_theme.dart';
// import '../../../vocabulary/domain/entities/vocabulary_word.dart';
// import '../providers/revision_providers.dart';

// class RevisionScreen extends ConsumerStatefulWidget {
//   const RevisionScreen({super.key});

//   @override
//   ConsumerState<RevisionScreen> createState() => _RevisionScreenState();
// }

// class _RevisionScreenState extends ConsumerState<RevisionScreen> {
//   List<VocabularyWord> _words = [];

//   bool _isLoading = true;
//   bool _isSaving = false;
//   bool _meaningRevealed = false;

//   int _currentIndex = 0;
//   int _rememberedCount = 0;
//   int _forgottenCount = 0;

//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(_loadDueWords);
//   }

//   Future<void> _loadDueWords() async {
//     try {
//       final words = await ref.read(dueWordsProvider.future);

//       if (!mounted) return;

//       setState(() {
//         _words = words;
//         _isLoading = false;
//       });
//     } catch (error) {
//       if (!mounted) return;

//       setState(() {
//         _isLoading = false;
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Could not load your revision words.')),
//       );
//     }
//   }

//   VocabularyWord? get _currentWord {
//     if (_currentIndex >= _words.length) return null;
//     return _words[_currentIndex];
//   }

//   int get _completedCount => _rememberedCount + _forgottenCount;

//   int get _remainingCount {
//     return (_words.length - _completedCount).clamp(0, _words.length);
//   }

//   bool get _isFinished {
//     return !_isLoading && _words.isNotEmpty && _currentIndex >= _words.length;
//   }

//   Future<void> _rememberWord() async {
//     final word = _currentWord;

//     if (word == null || word.id == null || _isSaving) return;

//     setState(() {
//       _isSaving = true;
//     });

//     try {
//       // await ref.read(recordRevisionProvider)(
//       //   wordId: word.id!,
//       //   remembered: true,
//       // );

//       if (!mounted) return;

//       setState(() {
//         _rememberedCount++;
//         _isSaving = false;
//       });

//       _moveToNextWord();
//     } catch (error) {
//       if (!mounted) return;

//       setState(() {
//         _isSaving = false;
//       });

//       _showError('Could not save your revision. Please try again.');
//     }
//   }

//   Future<void> _showMeaning() async {
//     final word = _currentWord;

//     if (word == null || word.id == null || _isSaving || _meaningRevealed) {
//       return;
//     }

//     setState(() {
//       _isSaving = true;
//     });

//     try {
//       // await ref.read(recordRevisionProvider)(
//       //   wordId: word.id!,
//       //   remembered: false,
//       // );

//       if (!mounted) return;

//       setState(() {
//         _forgottenCount++;
//         _meaningRevealed = true;
//         _isSaving = false;
//       });
//     } catch (error) {
//       if (!mounted) return;

//       setState(() {
//         _isSaving = false;
//       });

//       _showError('Could not save your revision. Please try again.');
//     }
//   }

//   void _moveToNextWord() {
//     if (!mounted) return;

//     setState(() {
//       _currentIndex++;
//       _meaningRevealed = false;
//     });

//     if (_currentIndex >= _words.length) {
//       // Refresh the provider so the next revision session uses
//       // the latest database schedule.
//       ref.invalidate(dueWordsProvider);
//       ref.invalidate(homeStatsProvider);
//     }
//   }

//   void _showError(String message) {
//     ScaffoldMessenger.of(context)
//         .showSnackBar(SnackBar(content: Text(message)));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'Revision',
//           style: TextStyle(fontWeight: FontWeight.w700),
//         ),
//       ),
//       body: SafeArea(child: _buildBody()),
//     );
//   }

//   Widget _buildBody() {
//     if (_isLoading) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     if (_words.isEmpty) {
//       return _buildEmptyState();
//     }

//     if (_isFinished) {
//       return _buildCompletionState();
//     }

//     return _buildRevisionContent(_currentWord!);
//   }

//   Widget _buildEmptyState() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(28),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(22),
//               decoration: const BoxDecoration(
//                 color: AppTheme.sage,
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(
//                 Icons.check_circle_outline,
//                 color: AppTheme.primary,
//                 size: 44,
//               ),
//             ),
//             const SizedBox(height: 24),
//             const Text(
//               "You're all caught up!",
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 24,
//                 fontWeight: FontWeight.w700,
//                 color: AppTheme.textPrimary,
//               ),
//             ),
//             const SizedBox(height: 10),
//             const Text(
//               'No words are due for revision right now. '
//               'Come back when your next review is scheduled.',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 15,
//                 height: 1.6,
//                 color: AppTheme.textSecondary,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildRevisionContent(VocabularyWord word) {
//     final progress = _words.isEmpty ? 0.0 : _completedCount / _words.length;

//     return ListView(
//       padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
//       children: [
//         _buildProgressHeader(progress),
//         const SizedBox(height: 32),
//         Container(
//           padding: const EdgeInsets.all(24),
//           decoration: BoxDecoration(
//             color: AppTheme.surface,
//             borderRadius: BorderRadius.circular(22),
//             border: Border.all(color: AppTheme.sand),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'WORD TO REVISE',
//                 style: TextStyle(
//                   fontSize: 11,
//                   letterSpacing: 1.5,
//                   fontWeight: FontWeight.w700,
//                   color: AppTheme.textSecondary,
//                 ),
//               ),
//               const SizedBox(height: 24),
//               Center(
//                 child: Text(
//                   word.word,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     fontSize: 32,
//                     height: 1.25,
//                     fontWeight: FontWeight.w700,
//                     color: AppTheme.textPrimary,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 28),
//               if (_meaningRevealed) ...[
//                 const Divider(color: AppTheme.sand),
//                 const SizedBox(height: 18),
//                 const Text(
//                   'MEANING',
//                   style: TextStyle(
//                     fontSize: 11,
//                     letterSpacing: 1.3,
//                     fontWeight: FontWeight.w700,
//                     color: AppTheme.primary,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   word.meaning,
//                   style: const TextStyle(
//                     fontSize: 17,
//                     height: 1.6,
//                     color: AppTheme.textPrimary,
//                   ),
//                 ),
//                 if (word.example.trim().isNotEmpty) ...[
//                   const SizedBox(height: 20),
//                   const Text(
//                     'EXAMPLE',
//                     style: TextStyle(
//                       fontSize: 11,
//                       letterSpacing: 1.3,
//                       fontWeight: FontWeight.w700,
//                       color: AppTheme.primary,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     word.example,
//                     style: const TextStyle(
//                       fontSize: 15,
//                       height: 1.6,
//                       fontStyle: FontStyle.italic,
//                       color: AppTheme.textSecondary,
//                     ),
//                   ),
//                 ],
//               ] else
//                 const Center(
//                   child: Text(
//                     'Try to recall the meaning before revealing it.',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 14,
//                       height: 1.5,
//                       color: AppTheme.textSecondary,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 24),
//         if (_meaningRevealed)
//           ElevatedButton(
//             onPressed: _isSaving ? null : _moveToNextWord,
//             child: const Text('Next Word'),
//           )
//         else ...[
//           ElevatedButton(
//             onPressed: _isSaving ? null : _rememberWord,
//             child: _isSaving
//                 ? const SizedBox(
//                     height: 22,
//                     width: 22,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: Colors.white,
//                     ),
//                   )
//                 : const Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.check_circle_outline),
//                       SizedBox(width: 8),
//                       Text('I Remember'),
//                     ],
//                   ),
//           ),
//           const SizedBox(height: 12),
//           OutlinedButton(
//             onPressed: _isSaving ? null : _showMeaning,
//             style: OutlinedButton.styleFrom(
//               minimumSize: const Size(double.infinity, 54),
//               foregroundColor: AppTheme.primary,
//               side: const BorderSide(color: AppTheme.primary),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(14),
//               ),
//             ),
//             child: const Text('Show Meaning'),
//           ),
//         ],
//         const SizedBox(height: 20),
//         _buildSessionCounts(),
//       ],
//     );
//   }

//   Widget _buildProgressHeader(double progress) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text(
//               "Today's revision",
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//                 color: AppTheme.textPrimary,
//               ),
//             ),
//             Text(
//               '${_completedCount}/${_words.length}',
//               style: const TextStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//                 color: AppTheme.primary,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         ClipRRect(
//           borderRadius: BorderRadius.circular(20),
//           child: LinearProgressIndicator(
//             value: progress,
//             minHeight: 8,
//             backgroundColor: AppTheme.sage,
//             color: AppTheme.primary,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildSessionCounts() {
//     return Row(
//       children: [
//         Expanded(
//           child: _buildCountCard(
//             label: 'Remembered',
//             count: _rememberedCount,
//             icon: Icons.check_circle_outline,
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: _buildCountCard(
//             label: 'Forgotten',
//             count: _forgottenCount,
//             icon: Icons.refresh,
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: _buildCountCard(
//             label: 'Remaining',
//             count: _remainingCount,
//             icon: Icons.schedule,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildCountCard({
//     required String label,
//     required int count,
//     required IconData icon,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
//       decoration: BoxDecoration(
//         color: AppTheme.surface,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: AppTheme.sand),
//       ),
//       child: Column(
//         children: [
//           Icon(icon, size: 20, color: AppTheme.primary),
//           const SizedBox(height: 8),
//           Text(
//             '$count',
//             style: const TextStyle(
//               fontSize: 21,
//               fontWeight: FontWeight.w700,
//               color: AppTheme.textPrimary,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             label,
//             textAlign: TextAlign.center,
//             style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCompletionState() {
//     return Center(
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(22),
//               decoration: const BoxDecoration(
//                 color: AppTheme.sage,
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(
//                 Icons.auto_awesome,
//                 color: AppTheme.primary,
//                 size: 44,
//               ),
//             ),
//             const SizedBox(height: 24),
//             const Text(
//               'Revision complete!',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 26,
//                 fontWeight: FontWeight.w700,
//                 color: AppTheme.textPrimary,
//               ),
//             ),
//             const SizedBox(height: 10),
//             const Text(
//               "You've finished all the words due in this session.",
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 15,
//                 height: 1.5,
//                 color: AppTheme.textSecondary,
//               ),
//             ),
//             const SizedBox(height: 28),
//             _buildSessionCounts(),
//             const SizedBox(height: 28),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: const Text('Done'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:word_loom/features/revision/domain/entities/revision_stats.dart';
import 'package:word_loom/features/revision/presentation/providers/revision_providers.dart';

import '../../../vocabulary/domain/entities/vocabulary_word.dart';

class RevisionScreen extends ConsumerStatefulWidget {
  const RevisionScreen({super.key});

  @override
  ConsumerState<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends ConsumerState<RevisionScreen> {
  bool _meaningVisible = false;
  bool _isSaving = false;

  int _remembered = 0;
  int _forgotten = 0;

  Future<void> _recordReview(
    VocabularyWord word, {
    required bool remembered,
  }) async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final useCase = ref.read(recordRevisionProvider);

      if (remembered) {
        await useCase.markRemembered(word);
      } else {
        await useCase.markForgotten(word);
      }

      if (!mounted) return;

      setState(() {
        if (remembered) {
          _remembered++;
        } else {
          _forgotten++;
        }

        _meaningVisible = false;
        _isSaving = false;
      });

      ref.invalidate(dueWordsProvider);
      // ref.invalidate(todayRevisionStatsProvider);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save your review. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dueWords = ref.watch(dueWordsProvider);
    final statsAsync = ref.watch(todayRevisionStatsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Revision'), centerTitle: false),
      body: SafeArea(
        child: dueWords.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load revision words.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => ref.invalidate(dueWordsProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (words) {
            if (words.isEmpty) {
              return _buildCompletedState();
            }

            return _buildRevisionContent(words.first, words.length, statsAsync);
          },
        ),
      ),
    );
  }

  Widget _buildRevisionContent(
    VocabularyWord word,
    int remaining,
    AsyncValue<RevisionStats> statsAsync,
  ) {
    final totalReviewed = _remembered + _forgotten;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // _buildProgressCard(remaining),
        buildPersistentStats(statsAsync, remaining),
        const SizedBox(height: 28),

        Text(
          'WORDS REMAINING: $remaining',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),

        LinearProgressIndicator(
          value: totalReviewed + remaining == 0
              ? 0
              : totalReviewed / (totalReviewed + remaining),
        ),
        const SizedBox(height: 28),

        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
            child: Column(
              children: [
                const Icon(Icons.auto_stories_outlined, size: 36),
                const SizedBox(height: 20),
                Text(
                  word.word,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Try to recall the meaning before revealing it.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        OutlinedButton.icon(
          onPressed: _isSaving
              ? null
              : () {
                  setState(() {
                    _meaningVisible = !_meaningVisible;
                  });
                },
          icon: Icon(
            _meaningVisible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
          label: Text(_meaningVisible ? 'Hide meaning' : 'Reveal meaning'),
        ),

        if (_meaningVisible) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Meaning',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(word.meaning),
                  if (word.example.trim().isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Example',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(word.example),
                  ],
                ],
              ),
            ),
          ),
        ],

        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isSaving
                    ? null
                    : () => _recordReview(word, remembered: false),
                icon: const Icon(Icons.refresh),
                label: const Text('Forgot'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _isSaving
                    ? null
                    : () => _recordReview(word, remembered: true),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Remembered'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),

        if (_isSaving) ...[
          const SizedBox(height: 16),
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }

  Widget buildPersistentStats(
    AsyncValue<RevisionStats> statsAsync,
    int remaining,
  ) {
    return statsAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stackTrace) => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text("Couldn't load today's statistics."),
        ),
      ),
      data: (stats) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildStat('Remembered', stats.remembered, Colors.green),
              ),
              Expanded(
                child: _buildStat('Forgotten', stats.forgotten, Colors.red),
              ),
              Expanded(child: _buildStat('Remaining', remaining, Colors.blue)),
            ],
          ),
        ),
      ),
    );
  }

  // Widget _buildProgressCard(int remaining) {
  //   return Card(
  //     child: Padding(
  //       padding: const EdgeInsets.all(16),
  //       child: Row(
  //         children: [
  //           Expanded(
  //             child: _buildStat('Remembered', _remembered, Colors.green),
  //           ),
  //           Expanded(child: _buildStat('Forgotten', _forgotten, Colors.red)),
  //           Expanded(child: _buildStat('Remaining', remaining, Colors.blue)),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildStat(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildCompletedState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 64,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            Text(
              'All caught up!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'You have no words due for revision right now.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Text('Remembered: $_remembered  •  Forgot: $_forgotten'),
          ],
        ),
      ),
    );
  }
}
