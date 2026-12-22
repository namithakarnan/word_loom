import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/entities/vocabulary_word.dart';
import '../providers/vocabulary_providers.dart';

class WordDetailsScreen extends ConsumerStatefulWidget {
  final VocabularyWord word;

  const WordDetailsScreen({super.key, required this.word});

  @override
  ConsumerState<WordDetailsScreen> createState() => _WordDetailsScreenState();
}

class _WordDetailsScreenState extends ConsumerState<WordDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _wordController;
  late final TextEditingController _meaningController;
  late final TextEditingController _exampleController;

  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _wordController = TextEditingController(text: widget.word.word);
    _meaningController = TextEditingController(text: widget.word.meaning);
    _exampleController = TextEditingController(text: widget.word.example);
  }

  @override
  void dispose() {
    _wordController.dispose();
    _meaningController.dispose();
    _exampleController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  Future<void> _saveChanges() async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final original = widget.word;
    final editedWord = _wordController.text.trim();

    final updated = VocabularyWord(
      id: original.id,
      word: editedWord,
      normalizedWord: VocabularyWord.normalizeWord(editedWord),
      meaning: _meaningController.text.trim(),
      example: _exampleController.text.trim(),
      dateAdded: original.dateAdded,
      nextReviewAt: original.nextReviewAt,
      intervalStage: original.intervalStage,
      mastered: original.mastered,
      lastReviewedAt: original.lastReviewedAt,
      createdAt: original.createdAt,
      updatedAt: DateTime.now(),
    );

    setState(() => _isSaving = true);

    try {
      await ref.read(vocabularyNotifierProvider.notifier).updateWord(updated);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Word updated successfully.'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.of(context).pop(true);
    } on DatabaseException catch (error) {
      if (!mounted) return;

      final message = error.toString().toLowerCase();
      final isDuplicate =
          message.contains('unique constraint') ||
          message.contains('normalized_word');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isDuplicate
                ? 'Another saved word already has this spelling.'
                : 'Could not update the word. Please try again.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete word?'),
        content: Text(
          'Delete "${widget.word.word}" from your vocabulary? '
          'Its revision history will also be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ref
          .read(vocabularyNotifierProvider.notifier)
          .deleteWord(widget.word.id!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Word deleted.'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete this word.')),
      );
    }
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _buildReadOnlySection({
    required String label,
    required String value,
    bool italic = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            height: 1.6,
            color: AppTheme.textPrimary,
            fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.word;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Word' : 'Word Details'),
        actions: [
          if (!_isEditing)
            IconButton(
              tooltip: 'Edit word',
              onPressed: () {
                setState(() => _isEditing = true);
              },
              icon: const Icon(Icons.edit_outlined),
            ),
          if (!_isEditing)
            IconButton(
              tooltip: 'Delete word',
              onPressed: _confirmDelete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            children: [
              if (!_isEditing) ...[
                Text(
                  word.word,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 28),
                _buildReadOnlySection(label: 'Meaning', value: word.meaning),
                const SizedBox(height: 24),
                _buildReadOnlySection(
                  label: 'Example sentence',
                  value: word.example,
                  italic: true,
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.sage,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Revision status',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        word.mastered
                            ? 'Mastered — no automatic revisions scheduled.'
                            : word.nextReviewAt == null
                            ? 'No revision date scheduled.'
                            : 'Next revision: ${MaterialLocalizations.of(context).formatMediumDate(word.nextReviewAt!.toLocal())}',
                        style: const TextStyle(
                          height: 1.5,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const Text(
                  'Update your vocabulary entry',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 24),
                _buildLabel('Word'),
                TextFormField(
                  controller: _wordController,
                  validator: _validateRequired,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(hintText: 'Enter word'),
                ),
                const SizedBox(height: 20),
                _buildLabel('Meaning'),
                TextFormField(
                  controller: _meaningController,
                  validator: _validateRequired,
                  minLines: 2,
                  maxLines: 4,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Enter meaning',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                _buildLabel('Example sentence'),
                TextFormField(
                  controller: _exampleController,
                  validator: _validateRequired,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Enter example sentence',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Editing preserves your existing revision schedule.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _isSaving ? null : _saveChanges,
                  child: _isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Changes'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _isSaving
                      ? null
                      : () {
                          _wordController.text = word.word;
                          _meaningController.text = word.meaning;
                          _exampleController.text = word.example;

                          setState(() => _isEditing = false);
                        },
                  child: const Text(
                    'Cancel Editing',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
