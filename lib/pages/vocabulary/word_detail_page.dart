import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/word_entry.dart';
import '../../providers/vocabulary_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_widgets.dart';

class WordDetailPage extends StatefulWidget {
  final WordEntry word;

  const WordDetailPage({super.key, required this.word});

  @override
  State<WordDetailPage> createState() => _WordDetailPageState();
}

class _WordDetailPageState extends State<WordDetailPage> {
  final _noteController = TextEditingController();
  bool _loadingNote = true;
  bool _saving = false;
  String? _noteError;

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadNote() async {
    final provider = context.read<VocabularyProvider>();
    if (!provider.isSaved(widget.word.word)) {
      if (mounted) setState(() => _loadingNote = false);
      return;
    }

    try {
      final note = await provider.getPersonalNote(widget.word.word);
      if (!mounted) return;
      _noteController.text = note;
    } catch (_) {
      if (!mounted) return;
      _noteError = 'Could not load this personal context note.';
    } finally {
      if (mounted) setState(() => _loadingNote = false);
    }
  }

  Future<void> _toggleSave() async {
    final provider = context.read<VocabularyProvider>();
    setState(() => _saving = true);
    try {
      if (provider.isSaved(widget.word.word)) {
        await provider.removeWord(widget.word.word);
        _noteController.clear();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Removed from My Vocabulary')),
          );
        }
      } else {
        await provider.saveWord(widget.word);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved to My Vocabulary')),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update your saved words.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveNote() async {
    final provider = context.read<VocabularyProvider>();
    if (!provider.isSaved(widget.word.word)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Save this word before adding a context note.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await provider.savePersonalNote(
        widget.word.word,
        _noteController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Personal context saved')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your context note.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VocabularyProvider>();
    final isSaved = provider.isSaved(widget.word.word);
    final brightness = Theme.of(context).brightness;
    final accent = brightness == Brightness.dark
        ? AppColors.coral
        : AppColors.lightCrimson;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word details'),
        actions: [
          IconButton(
            tooltip: isSaved ? 'Remove from My Vocabulary' : 'Save vocabulary',
            onPressed: _saving ? null : _toggleSave,
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(21, 8, 21, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppGlassCard(
                spotlight: true,
                padding: const EdgeInsets.fromLTRB(22, 23, 22, 24),
                radius: 26,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WORD DETAIL',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.coral,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 17),
                    Hero(
                      tag: 'word-${widget.word.word.toLowerCase()}',
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          widget.word.word,
                          style: Theme.of(context).textTheme.displayMedium
                              ?.copyWith(
                                fontSize: 41,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),
                    if (widget.word.phonetic?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 7),
                      Text(
                        widget.word.phonetic!,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface
                              .withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                    if (widget.word.meanings.isNotEmpty) ...[
                      const SizedBox(height: 15),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: widget.word.meanings
                            .map(
                              (meaning) => _PartOfSpeechChip(
                                label: meaning.partOfSpeech,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              for (
                var index = 0;
                index < widget.word.meanings.length;
                index++
              ) ...[
                _MeaningSection(
                  meaning: widget.word.meanings[index],
                  index: index,
                ),
                const SizedBox(height: 12),
                if (widget.word.meanings[index].synonyms.isNotEmpty) ...[
                  _WordListSection(
                    title: 'Synonyms',
                    words: widget.word.meanings[index].synonyms,
                  ),
                  const SizedBox(height: 12),
                ],
                if (widget.word.meanings[index].antonyms.isNotEmpty) ...[
                  _WordListSection(
                    title: 'Antonyms',
                    words: widget.word.meanings[index].antonyms,
                  ),
                  const SizedBox(height: 12),
                ],
              ],
              if (widget.word.sourceUrls.isNotEmpty) ...[
                _DetailSection(
                  title: 'Source information',
                  icon: Icons.link_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: widget.word.sourceUrls
                        .map(
                          (source) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: SelectableText(
                              source,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: accent),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _DetailSection(
                title: 'Personal context',
                icon: Icons.edit_note_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _noteController,
                      enabled: isSaved && !_loadingNote && !_saving,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: isSaved
                            ? 'Write your own sentence or context...'
                            : 'Save this word to add a personal note.',
                      ),
                    ),
                    if (_noteError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _noteError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: isSaved && !_loadingNote && !_saving
                          ? _saveNote
                          : null,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save context'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 17),
              if (isSaved)
                OutlinedButton.icon(
                  onPressed: _saving ? null : _toggleSave,
                  icon: const Icon(Icons.bookmark_remove_outlined),
                  label: const Text('Remove from My Vocabulary'),
                )
              else
                AppActionButton(
                  label: 'Save to My Vocabulary',
                  icon: Icons.bookmark_add_outlined,
                  onPressed: _saving ? null : _toggleSave,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartOfSpeechChip extends StatelessWidget {
  final String label;

  const _PartOfSpeechChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
      ),
    );
  }
}

class _MeaningSection extends StatelessWidget {
  final WordMeaning meaning;
  final int index;

  const _MeaningSection({required this.meaning, required this.index});

  @override
  Widget build(BuildContext context) {
    return _DetailSection(
      title: index == 0 ? 'Definitions' : 'More definitions',
      icon: Icons.format_align_left_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (
            var definitionIndex = 0;
            definitionIndex < meaning.definitions.length;
            definitionIndex++
          ) ...[
            if (definitionIndex > 0) const Divider(height: 23),
            Text(
              '${definitionIndex + 1}. ${meaning.definitions[definitionIndex].definition}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textFor(Theme.of(context).brightness),
              ),
            ),
            if (meaning.definitions[definitionIndex].example
                    ?.trim()
                    .isNotEmpty ??
                false) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface
                      .withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline
                        .withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  '“${meaning.definitions[definitionIndex].example}”',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _DetailSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AppGlassCard(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: Theme.of(context).colorScheme.secondary,
              ),
              const SizedBox(width: 9),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _WordListSection extends StatelessWidget {
  final String title;
  final List<String> words;

  const _WordListSection({required this.title, required this.words});

  @override
  Widget build(BuildContext context) {
    return _DetailSection(
      title: title,
      icon: title == 'Synonyms' ? Icons.link_rounded : Icons.swap_horiz_rounded,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: words
            .map(
              (word) => Chip(
                label: Text(word),
                backgroundColor: AppColors.cardFor(
                  Theme.of(context).brightness,
                ),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outline
                      .withValues(alpha: 0.5),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
