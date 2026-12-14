import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/word_entry.dart';
import '../../providers/vocabulary_provider.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/vocabulary_components.dart';
import '../vocabulary/word_detail_page.dart';

class ExplorePage extends StatefulWidget {
  final String? initialCategory;

  const ExplorePage({super.key, this.initialCategory});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _searchController = TextEditingController();
  String _submittedQuery = '';

  @override
  void didUpdateWidget(covariant ExplorePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategory != null &&
        widget.initialCategory != oldWidget.initialCategory) {
      _searchController.text = _suggestedTerm(widget.initialCategory!);
      _submittedQuery = '';
      context.read<VocabularyProvider>().clearSearch();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _suggestedTerm(String category) {
    const terms = {
      'Academic English': 'analyze',
      'Daily Conversation': 'conversation',
      'Business English': 'negotiate',
      'Technology': 'algorithm',
      'Emotions & Personality': 'empathetic',
    };
    return terms[category] ?? '';
  }

  Future<void> _search([String? word]) async {
    final query = (word ?? _searchController.text).trim();
    final provider = context.read<VocabularyProvider>();
    if (query.isEmpty) {
      setState(() => _submittedQuery = '');
      provider.clearSearch();
      return;
    }

    setState(() => _submittedQuery = query.toLowerCase());
    await provider.searchWord(query);
  }

  @override
  Widget build(BuildContext context) {
    final searchState = context
        .select<VocabularyProvider, (String, WordEntry?, bool, String?)>(
          (provider) => (
            provider.searchQuery,
            provider.currentWord,
            provider.isLoading,
            provider.errorMessage,
          ),
        );
    final isCurrentSearch =
        _submittedQuery.isNotEmpty && searchState.$1 == _submittedQuery;
    final result = isCurrentSearch ? searchState.$2 : null;
    final isLoading = isCurrentSearch && searchState.$3;
    final errorMessage = isCurrentSearch ? searchState.$4 : null;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => _search(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Explore Vocabulary',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.initialCategory == null
                          ? 'Find a word, then follow its meaning into context.'
                          : 'Explore a word from ${widget.initialCategory}.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    AppSearchBar(
                      controller: _searchController,
                      onSearch: () => _search(),
                      onSubmitted: _search,
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
              sliver: SliverToBoxAdapter(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  child: isLoading
                      ? const SizedBox(
                          key: ValueKey('loading'),
                          height: 260,
                          child: LoadingState(
                            message: 'Looking up your word...',
                          ),
                        )
                      : errorMessage != null
                      ? Padding(
                          key: const ValueKey('error'),
                          padding: const EdgeInsets.only(top: 18),
                          child: ErrorState(
                            message: errorMessage,
                            onRetry: () => _search(_submittedQuery),
                          ),
                        )
                      : result != null
                      ? VocabularyWordCard(
                          key: ValueKey('result-${result.word.toLowerCase()}'),
                          word: result,
                          eyebrow: 'Dictionary result',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => WordDetailPage(word: result),
                            ),
                          ),
                        )
                      : const _ExploreEmptyState(key: ValueKey('empty')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreEmptyState extends StatelessWidget {
  const _ExploreEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 25),
      child: AppGlassCard(
        padding: const EdgeInsets.fromLTRB(22, 23, 22, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.manage_search_rounded,
              size: 25,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Start with a word.',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 7),
            Text(
              'Search the English dictionary to see definitions, examples, synonyms, and antonyms.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
