import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../utils/app_colors.dart';
import 'app_widgets.dart';

class VocabularyWordCard extends StatelessWidget {
  final WordEntry word;
  final VoidCallback onTap;
  final String? eyebrow;
  final Widget? trailingAction;
  final bool compact;

  const VocabularyWordCard({
    super.key,
    required this.word,
    required this.onTap,
    this.eyebrow,
    this.trailingAction,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final meaning = word.meanings.isEmpty ? null : word.meanings.first;
    final definition = meaning != null && meaning.definitions.isNotEmpty
        ? meaning.definitions.first.definition
        : 'No definition available.';

    return AppGlassCard(
      padding: EdgeInsets.all(compact ? 16 : 21),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[
                  Text(
                    eyebrow!.toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                      letterSpacing: 1.1,
                    ),
                  ),
                  SizedBox(height: compact ? 11 : 16),
                ],
                Hero(
                  tag: 'word-${word.word.toLowerCase()}',
                  child: Material(
                    color: Colors.transparent,
                    child: Text(
                      word.word,
                      style: compact
                          ? Theme.of(context).textTheme.titleLarge
                          : Theme.of(context).textTheme.displaySmall?.copyWith(
                              fontSize: 34,
                              fontWeight: FontWeight.w600,
                            ),
                    ),
                  ),
                ),
                if (word.phonetic?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 4),
                  Text(
                    word.phonetic!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                if (meaning != null) ...[
                  const SizedBox(height: 9),
                  Text(
                    meaning.partOfSpeech,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  definition,
                  maxLines: compact ? 2 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textFor(Theme.of(context).brightness),
                  ),
                ),
              ],
            ),
          ),
          if (trailingAction != null) ...[
            const SizedBox(width: 4),
            trailingAction!,
          ],
        ],
      ),
    );
  }
}

class VocabularyFlashcard extends StatelessWidget {
  final WordEntry word;
  final bool revealed;

  const VocabularyFlashcard({
    super.key,
    required this.word,
    required this.revealed,
  });

  @override
  Widget build(BuildContext context) {
    final meaning = word.meanings.isNotEmpty ? word.meanings.first : null;
    final definition = meaning != null && meaning.definitions.isNotEmpty
        ? meaning.definitions.first.definition
        : 'No definition available.';
    final example = meaning != null && meaning.definitions.isNotEmpty
        ? meaning.definitions.first.example
        : null;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppGlassCard(
      spotlight: revealed,
      radius: 28,
      padding: const EdgeInsets.all(27),
      child: Center(
        child: revealed
            ? _FlashcardBack(
                definition: definition,
                example: example,
                isDark: isDark,
              )
            : _FlashcardFront(word: word, meaning: meaning),
      ),
    );
  }
}

class _FlashcardFront extends StatelessWidget {
  final WordEntry word;
  final WordMeaning? meaning;

  const _FlashcardFront({required this.word, required this.meaning});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'WORD',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.secondary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 17),
        Text(
          word.word,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall
              ?.copyWith(fontSize: 39, fontWeight: FontWeight.w600),
        ),
        if (word.phonetic?.isNotEmpty ?? false) ...[
          const SizedBox(height: 9),
          Text(word.phonetic!, style: Theme.of(context).textTheme.bodyLarge),
        ],
        if (meaning != null) ...[
          const SizedBox(height: 13),
          Text(
            meaning!.partOfSpeech.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.secondary,
              letterSpacing: 1.1,
            ),
          ),
        ],
        const SizedBox(height: 28),
        Text(
          'Tap to reveal the definition',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _FlashcardBack extends StatelessWidget {
  final String definition;
  final String? example;
  final bool isDark;

  const _FlashcardBack({
    required this.definition,
    required this.example,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.primaryText : AppColors.lightText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.lightbulb_outline_rounded,
          size: 25,
          color: Theme.of(context).colorScheme.secondary,
        ),
        const SizedBox(height: 16),
        Text(
          definition,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: textColor, height: 1.45),
        ),
        if (example?.trim().isNotEmpty ?? false) ...[
          const SizedBox(height: 18),
          Text(
            '“$example”',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: textColor.withValues(alpha: 0.78),
              fontStyle: FontStyle.italic,
              height: 1.45,
            ),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          'Tap to return to the word',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: textColor.withValues(alpha: 0.7)),
        ),
      ],
    );
  }
}
