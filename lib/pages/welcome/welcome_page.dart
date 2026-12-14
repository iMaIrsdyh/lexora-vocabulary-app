import 'package:flutter/material.dart';

import '../../widgets/app_widgets.dart';

class WelcomePage extends StatelessWidget {
  final VoidCallback onGetStarted;

  const WelcomePage({super.key, required this.onGetStarted});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final illustrationHeight = constraints.maxHeight < 700
              ? 215.0
              : 270.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(26, 18, 26, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 42,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const BrandMark(size: 42),
                      const SizedBox(width: 12),
                      Text(
                        'LEXORA',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: illustrationHeight,
                    child: Center(
                      child: Container(
                        width: 176,
                        height: 142,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: theme.colorScheme.outline),
                        ),
                        child: Icon(
                          Icons.menu_book_rounded,
                          size: 88,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Discover the\nPower of Words.',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontSize: 36,
                      height: 1.13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Explore vocabulary. Understand context. Express yourself.',
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
                  ),
                  const SizedBox(height: 26),
                  AppActionButton(
                    label: 'Get Started',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: onGetStarted,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
