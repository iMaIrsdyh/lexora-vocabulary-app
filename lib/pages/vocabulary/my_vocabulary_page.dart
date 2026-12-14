import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/word_entry.dart';
import '../../providers/vocabulary_provider.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/vocabulary_components.dart';
import 'word_detail_page.dart';

class MyVocabularyPage extends StatelessWidget {
  final VoidCallback onExplore;

  const MyVocabularyPage({super.key, required this.onExplore});

  Future<bool> _confirmDelete(BuildContext context, String word) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove saved word?'),
        content: Text('Remove “$word” from My Vocabulary?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep word'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    return confirmed == true;
  }

  Future<void> _remove(BuildContext context, String word) async {
    if (!await _confirmDelete(context, word) || !context.mounted) return;
    try {
      await context.read<VocabularyProvider>().removeWord(word);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$word removed')));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not remove this saved word.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vocabularyState = context
        .select<VocabularyProvider, (bool, String?, int)>(
          (provider) => (
            provider.isLoadingSavedWords,
            provider.savedWordsError,
            provider.savedWordsRevision,
          ),
        );
    final vocabulary = context.read<VocabularyProvider>();
    final words = vocabulary.savedWords;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Vocabulary',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'A collection of words worth remembering.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: vocabularyState.$1
                    ? const LoadingState(
                        message: 'Loading your saved vocabulary...',
                      )
                    : vocabularyState.$2 != null
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
                        child: ErrorState(
                          message: vocabularyState.$2!,
                          onRetry: vocabulary.loadSavedWords,
                        ),
                      )
                    : words.isEmpty
                    ? _emptyList(context)
                    : RefreshIndicator(
                        onRefresh: vocabulary.loadSavedWords,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
                          itemCount: words.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 13),
                                child: Text(
                                  '${words.length} saved word${words.length == 1 ? '' : 's'}',
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                      ),
                                ),
                              );
                            }
                            final word = words[index - 1];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 11),
                              child: _SavedWordCard(
                                word: word,
                                onRemove: () => _remove(context, word.word),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyList(BuildContext context) {
    return RefreshIndicator(
      onRefresh: context.read<VocabularyProvider>().loadSavedWords,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: EmptyState(
              icon: Icons.bookmarks_outlined,
              title: 'Your collection is waiting.',
              message: 'Explore the dictionary and save words you want to understand and remember.',
              buttonLabel: 'Explore vocabulary',
              onPressed: onExplore,
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedWordCard extends StatelessWidget {
  final WordEntry word;
  final Future<void> Function() onRemove;

  const _SavedWordCard({required this.word, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(word.word.toLowerCase()),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await onRemove();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: VocabularyWordCard(
        word: word,
        compact: true,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => WordDetailPage(word: word))),
        trailingAction: IconButton(
          tooltip: 'Remove from My Vocabulary',
          onPressed: onRemove,
          icon: Icon(
            Icons.bookmark_rounded,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
      ),
    );
  }
}
