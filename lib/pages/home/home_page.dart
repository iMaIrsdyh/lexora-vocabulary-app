import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/word_entry.dart';
import '../../providers/vocabulary_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_widgets.dart';
import '../practice/practice_page.dart';
import '../vocabulary/word_detail_page.dart';

class HomePage extends StatefulWidget {
  final ValueChanged<String> onCategorySelected;
  final VoidCallback? onProfileTap;
  final VoidCallback? onExplore;
  final VoidCallback? onVocabularyTap;

  const HomePage({
    super.key,
    required this.onCategorySelected,
    this.onProfileTap,
    this.onExplore,
    this.onVocabularyTap,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  final _categories = const [
    'Academic English',
    'Daily Conversation',
    'Business English',
    'Technology',
    'Emotions & Personality',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search([String? word]) async {
    final query = (word ?? _searchController.text).trim();
    if (query.isEmpty) {
      context.read<VocabularyProvider>().clearSearch();
      return;
    }

    final provider = context.read<VocabularyProvider>();
    await provider.searchWord(query);
    if (!mounted || provider.searchQuery != query.toLowerCase()) return;

    if (provider.currentWord != null) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => WordDetailPage(word: provider.currentWord!),
        ),
      );
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  void _openWord(WordEntry word) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => WordDetailPage(word: word)));
  }

  IconData _categoryIcon(String category) {
    if (category.contains('Academic')) return Icons.school_outlined;
    if (category.contains('Daily')) return Icons.chat_bubble_outline_rounded;
    if (category.contains('Business')) return Icons.work_outline_rounded;
    if (category.contains('Technology')) return Icons.memory_rounded;
    return Icons.favorite_border_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final homeState = context
        .select<VocabularyProvider, (WordEntry?, int, bool)>((provider) {
          final words = provider.savedWords;
          return (
            words.isEmpty ? null : words.first,
            words.length,
            provider.isLoading,
          );
        });
    final featured = homeState.$1;
    final savedWordCount = homeState.$2;
    final meaning = featured != null && featured.meanings.isNotEmpty
        ? featured.meanings.first
        : null;
    final definition = meaning != null && meaning.definitions.isNotEmpty
        ? meaning.definitions.first.definition
        : null;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: context.read<VocabularyProvider>().loadSavedWords,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const BrandMark(size: 42),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            'LEXORA',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.8,
                                ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Profile and settings',
                          onPressed: widget.onProfileTap,
                          icon: const Icon(Icons.person_outline_rounded),
                          style: IconButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            side: BorderSide(
                              color: Theme.of(context).colorScheme.outline
                                  .withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 27),
                    Text(
                      'Welcome back',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.secondaryTextFor(
                          Theme.of(context).brightness,
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Master Every Word.',
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(fontSize: 34, height: 1.12),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      'Expand your vocabulary and express yourself with confidence.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 21),
                    AppSearchBar(
                      controller: _searchController,
                      onSearch: () => _search(),
                      onSubmitted: _search,
                    ),
                    if (homeState.$3) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(minHeight: 2),
                    ],
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
              sliver: SliverList.list(
                children: [
                  const SizedBox(height: 18),
                  const _HomeImageBanner(),
                  const SizedBox(height: 24),
                  SectionHeader(
                    title: 'Word spotlight',
                    actionLabel: 'Explore',
                    onAction: widget.onExplore,
                  ),
                  const SizedBox(height: 12),
                  AppGlassCard(
                    spotlight: true,
                    padding: const EdgeInsets.all(21),
                    radius: 26,
                    onTap: featured == null
                        ? widget.onExplore
                        : () => _openWord(featured),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'WORD SPOTLIGHT',
                                style: TextStyle(
                                  color: AppColors.coral,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            Icon(
                              featured == null
                                  ? Icons.search_rounded
                                  : Icons.arrow_outward_rounded,
                              size: 19,
                              color: AppColors.coral,
                            ),
                          ],
                        ),
                        const SizedBox(height: 19),
                        if (featured == null) ...[
                          Text(
                            'Your next word belongs here.',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            'Find a word worth keeping and make it your own.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          _SpotlightAction(
                            label: 'Explore vocabulary',
                            onTap: widget.onExplore,
                          ),
                        ] else ...[
                          Hero(
                            tag: 'word-${featured.word.toLowerCase()}',
                            child: Material(
                              color: Colors.transparent,
                              child: Text(
                                featured.word,
                                style: Theme.of(context).textTheme.displaySmall
                                    ?.copyWith(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ),
                          if (featured.phonetic?.isNotEmpty ?? false) ...[
                            const SizedBox(height: 6),
                            Text(
                              featured.phonetic!,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                          if (meaning != null) ...[
                            const SizedBox(height: 9),
                            Text(
                              meaning.partOfSpeech.toUpperCase(),
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondary,
                                    letterSpacing: 1.1,
                                  ),
                            ),
                          ],
                          if (definition != null) ...[
                            const SizedBox(height: 13),
                            Text(
                              definition,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                          const SizedBox(height: 17),
                          _SpotlightAction(
                            label: 'View details',
                            onTap: () => _openWord(featured),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 27),
                  const SectionHeader(title: 'Explore by category'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 46,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        return ActionChip(
                          avatar: Icon(
                            _categoryIcon(category),
                            size: 17,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                          label: Text(category),
                          onPressed: () => widget.onCategorySelected(category),
                          backgroundColor: AppColors.cardFor(
                            Theme.of(context).brightness,
                          ),
                          side: BorderSide(
                            color: Theme.of(context).colorScheme.outline
                                .withValues(alpha: 0.52),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 27),
                  const SectionHeader(title: 'Your learning'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _OverviewCard(
                          icon: Icons.bookmark_outline_rounded,
                          value: '$savedWordCount',
                          label: 'Saved words',
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: _OverviewCard(
                          icon: Icons.style_outlined,
                          value: '$savedWordCount',
                          label: 'Ready to practice',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PracticePage(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  const SectionHeader(title: 'Quick actions'),
                  const SizedBox(height: 10),
                  AppGlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        ListTile(
                          minVerticalPadding: 8,
                          leading: Icon(
                            Icons.style_rounded,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                          title: const Text('Vocabulary Practice'),
                          subtitle: const Text(
                            'Review the words you have saved',
                          ),
                          trailing: const Icon(Icons.arrow_forward_rounded),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PracticePage(),
                            ),
                          ),
                        ),
                        Divider(
                          indent: 18,
                          endIndent: 18,
                          color: Theme.of(context).colorScheme.outline
                              .withValues(alpha: 0.45),
                        ),
                        ListTile(
                          minVerticalPadding: 8,
                          leading: Icon(
                            Icons.bookmarks_outlined,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                          title: const Text('My Vocabulary'),
                          subtitle: const Text('Open your personal collection'),
                          trailing: const Icon(Icons.arrow_forward_rounded),
                          onTap: widget.onVocabularyTap,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeImageBanner extends StatelessWidget {
  const _HomeImageBanner();

  static const _imageUrl =
      'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=1200&q=80';

  @override
  Widget build(BuildContext context) {
    final fallbackColor = Theme.of(context).colorScheme.surfaceContainerHighest;
    final iconColor = Theme.of(context).colorScheme.secondary;

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        width: double.infinity,
        height: 144,
        child: Image.network(
          _imageUrl,
          key: const ValueKey('home-educational-banner'),
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return ColoredBox(
              color: fallbackColor,
              child: const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: fallbackColor,
            child: Center(
              child: Icon(Icons.menu_book_outlined, color: iconColor, size: 32),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpotlightAction extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _SpotlightAction({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.coral,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 7),
        const Icon(
          Icons.arrow_forward_rounded,
          size: 17,
          color: AppColors.coral,
        ),
        if (onTap != null)
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: label,
                onPressed: onTap,
                icon: const Icon(
                  Icons.north_east_rounded,
                  color: AppColors.coral,
                  size: 19,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final VoidCallback? onTap;

  const _OverviewCard({
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppGlassCard(
      padding: const EdgeInsets.all(15),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(height: 13),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
