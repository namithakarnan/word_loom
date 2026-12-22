import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:word_loom/features/vocabulary/presentation/screens/word_details_screen.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/entities/vocabulary_word.dart';
import '../providers/vocabulary_providers.dart';
import 'add_word_screen.dart';

class SavedWordsScreen extends ConsumerStatefulWidget {
  const SavedWordsScreen({super.key});

  @override
  ConsumerState<SavedWordsScreen> createState() => _SavedWordsScreenState();
}

class _SavedWordsScreenState extends ConsumerState<SavedWordsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddWord() async {
    await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const AddWordScreen()));
  }

  Map<DateTime, List<VocabularyWord>> _groupByDate(List<VocabularyWord> words) {
    final groups = <DateTime, List<VocabularyWord>>{};

    for (final word in words) {
      final date = word.dateAdded;
      final day = DateTime(date.year, date.month, date.day);

      groups.putIfAbsent(day, () => []).add(word);
    }

    return groups;
  }

  String _dateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (date == today) return 'Today';
    if (date == yesterday) return 'Yesterday';

    return DateFormat('d MMMM yyyy').format(date);
  }

  Future<void> _openWordDetails(VocabularyWord word) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => WordDetailsScreen(word: word)),
    );
  }

  // void _showWordDetails(VocabularyWord word) {
  //   showModalBottomSheet<void>(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: AppTheme.background,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //     ),
  //     builder: (context) {
  //       return SafeArea(
  //         child: Padding(
  //           padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
  //           child: SingleChildScrollView(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 Center(
  //                   child: Container(
  //                     width: 42,
  //                     height: 4,
  //                     decoration: BoxDecoration(
  //                       color: AppTheme.sand,
  //                       borderRadius: BorderRadius.circular(8),
  //                     ),
  //                   ),
  //                 ),
  //                 const SizedBox(height: 24),
  //                 Text(
  //                   word.word,
  //                   style: const TextStyle(
  //                     fontSize: 28,
  //                     fontWeight: FontWeight.bold,
  //                     color: AppTheme.textPrimary,
  //                   ),
  //                 ),
  //                 const SizedBox(height: 20),
  //                 const Text(
  //                   'MEANING',
  //                   style: TextStyle(
  //                     fontSize: 12,
  //                     letterSpacing: 1.2,
  //                     fontWeight: FontWeight.w700,
  //                     color: AppTheme.textSecondary,
  //                   ),
  //                 ),
  //                 const SizedBox(height: 8),
  //                 Text(
  //                   word.meaning,
  //                   style: const TextStyle(
  //                     fontSize: 16,
  //                     height: 1.5,
  //                     color: AppTheme.textPrimary,
  //                   ),
  //                 ),
  //                 const SizedBox(height: 24),
  //                 const Text(
  //                   'EXAMPLE',
  //                   style: TextStyle(
  //                     fontSize: 12,
  //                     letterSpacing: 1.2,
  //                     fontWeight: FontWeight.w700,
  //                     color: AppTheme.textSecondary,
  //                   ),
  //                 ),
  //                 const SizedBox(height: 8),
  //                 Text(
  //                   word.example,
  //                   style: const TextStyle(
  //                     fontSize: 16,
  //                     height: 1.5,
  //                     fontStyle: FontStyle.italic,
  //                     color: AppTheme.textPrimary,
  //                   ),
  //                 ),
  //                 const SizedBox(height: 24),
  //                 SizedBox(
  //                   width: double.infinity,
  //                   child: OutlinedButton(
  //                     onPressed: () => Navigator.pop(context),
  //                     child: const Text('Close'),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  Widget _buildWordCard(VocabularyWord word) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => _openWordDetails(word),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppTheme.sage,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.menu_book_outlined,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word.word,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      word.meaning,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({required bool searching}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              searching ? Icons.search_off : Icons.auto_stories_outlined,
              size: 58,
              color: AppTheme.primary,
            ),
            const SizedBox(height: 18),
            Text(
              searching ? 'No words found' : 'Your journal starts here',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              searching
                  ? 'Try another word or check your spelling.'
                  : 'Save your first word with its meaning '
                        'and an example.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppTheme.textSecondary,
              ),
            ),
            if (!searching) ...[
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: _openAddWord,
                icon: const Icon(Icons.add),
                label: const Text('Add your first word'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wordsState = ref.watch(vocabularyNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Saved Words',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: TextField(
                controller: _searchController,
                onChanged: (query) {
                  ref
                      .read(vocabularyNotifierProvider.notifier)
                      .searchWords(query);
                },
                decoration: InputDecoration(
                  hintText: 'Search your vocabulary',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            ref
                                .read(vocabularyNotifierProvider.notifier)
                                .loadWords();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
            ),
            Expanded(
              child: wordsState.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Could not load your saved words.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () {
                            ref
                                .read(vocabularyNotifierProvider.notifier)
                                .loadWords();
                          },
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (words) {
                  if (words.isEmpty) {
                    return _buildEmptyState(
                      searching: _searchController.text.isNotEmpty,
                    );
                  }

                  final groups = _groupByDate(words);
                  final dates = groups.keys.toList()
                    ..sort((a, b) => b.compareTo(a));

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Text(
                          '${words.length} '
                          '${words.length == 1 ? 'word' : 'words'} saved',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      for (final date in dates) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 12),
                          child: Text(
                            _dateLabel(date),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                        for (final word in groups[date]!) _buildWordCard(word),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddWord,
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Word'),
      ),
    );
  }
}
