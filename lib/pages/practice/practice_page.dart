import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/vocabulary_provider.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/vocabulary_components.dart';

class PracticePage extends StatefulWidget {
  const PracticePage({super.key});

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  int _index = 0;
  bool _revealed = false;

  void _next(int total) {
    if (total == 0) return;
    setState(() {
      _index = (_index + 1) % total;
      _revealed = false;
    });
  }

  void _previous(int total) {
    if (total == 0) return;
    setState(() {
      _index = (_index - 1 + total) % total;
      _revealed = false;
    });
  }

  void _reset() {
    setState(() {
      _index = 0;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final vocabulary = context.watch<VocabularyProvider>();
    final words = vocabulary.savedWords;
    final currentIndex = words.isEmpty ? 0 : _index % words.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary Practice'),
        actions: [
          if (words.isNotEmpty)
            IconButton(
              tooltip: 'Reset cards',
              onPressed: _reset,
              icon: const Icon(Icons.restart_alt_rounded),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(21, 8, 21, 24),
              child: vocabulary.isLoadingSavedWords
                  ? const LoadingState(
                      message: 'Loading your saved vocabulary...',
                    )
                  : vocabulary.savedWordsError != null
                  ? ErrorState(
                      message: vocabulary.savedWordsError!,
                      onRetry: vocabulary.loadSavedWords,
                    )
                  : words.isEmpty
                  ? const EmptyState(
                      icon: Icons.style_outlined,
                      title: 'Nothing to practice yet.',
                      message: 'Save a word from Explore and it will appear here as a flashcard.',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recall first. Reveal when you’re ready.',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 17),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'CARD ${currentIndex + 1} OF ${words.length}',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                      letterSpacing: 1.15,
                                    ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _reset,
                              icon: const Icon(Icons.restart_alt_rounded),
                              label: const Text('Reset'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _revealed = !_revealed),
                            onHorizontalDragEnd: (details) {
                              final velocity = details.primaryVelocity ?? 0;
                              if (velocity < -250) {
                                _next(words.length);
                              } else if (velocity > 250) {
                                _previous(words.length);
                              }
                            },
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: VocabularyFlashcard(
                                key: ValueKey(
                                  '${words[currentIndex].word}-$_revealed',
                                ),
                                word: words[currentIndex],
                                revealed: _revealed,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _previous(words.length),
                                icon: const Icon(Icons.arrow_back_rounded),
                                label: const Text('Previous'),
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _next(words.length),
                                icon: const Icon(Icons.arrow_forward_rounded),
                                label: const Text('Next'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
