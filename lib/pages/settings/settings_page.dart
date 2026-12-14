import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../../providers/app_settings_provider.dart';
import '../../providers/vocabulary_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_widgets.dart';
import '../auth/login_page.dart';
import '../auth/register_page.dart';
import '../practice/practice_page.dart';

class SettingsPage extends StatefulWidget {
  final AuthService authService;
  final VoidCallback? onVocabularyTap;

  const SettingsPage({
    super.key,
    required this.authService,
    this.onVocabularyTap,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Future<void> _openLogin() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LoginPage(authService: widget.authService),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openRegister() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RegisterPage(authService: widget.authService),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _signOut() async {
    try {
      await widget.authService.signOut();
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('You have signed out.')));
    } on AuthConfigurationException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthService.messageForError(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsProvider>();
    final savedWordCount = context.select<VocabularyProvider, int>(
      (provider) => provider.savedWords.length,
    );
    final user = widget.authService.currentUser;
    final name = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!
        : user?.email ?? 'LEXORA Explorer';
    final accountStatus = user != null
        ? user.email ?? 'Authenticated'
        : widget.authService.isConfigured
        ? 'Guest account'
        : 'Guest account · Firebase unavailable';

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
            children: [
              Text(
                'Profile & Settings',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 17),
              AppGlassCard(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const BrandMark(size: 54),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            accountStatus,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      user == null
                          ? Icons.person_outline_rounded
                          : Icons.verified_user_outlined,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 27),
              const SectionHeader(title: 'Appearance'),
              const SizedBox(height: 11),
              AppGlassCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: SwitchListTile(
                  secondary: Icon(
                    settings.isDarkMode
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  title: const Text('Dark mode'),
                  subtitle: Text(
                    settings.isDarkMode
                        ? 'Obsidian and crimson'
                        : 'Warm ivory and burgundy',
                  ),
                  value: settings.isDarkMode,
                  onChanged: (value) async {
                    try {
                      await context.read<AppSettingsProvider>().setDarkMode(
                        value,
                      );
                    } catch (_) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Could not save your appearance preference.',
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(height: 25),
              const SectionHeader(title: 'Learning'),
              const SizedBox(height: 11),
              AppGlassCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.style_outlined,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      title: const Text('Vocabulary Practice'),
                      subtitle: const Text('Review your saved words'),
                      trailing: const Icon(Icons.arrow_forward_rounded),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const PracticePage()),
                      ),
                    ),
                    Divider(
                      indent: 18,
                      endIndent: 18,
                      color: Theme.of(context).colorScheme.outline
                          .withValues(alpha: 0.45),
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.bookmarks_outlined,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      title: const Text('My Vocabulary'),
                      subtitle: Text('$savedWordCount saved words'),
                      trailing: const Icon(Icons.arrow_forward_rounded),
                      onTap: widget.onVocabularyTap,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              const SectionHeader(title: 'Account'),
              const SizedBox(height: 11),
              AppGlassCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    if (user == null) ...[
                      ListTile(
                        leading: Icon(
                          Icons.login_rounded,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        title: const Text('Login'),
                        subtitle: Text(
                          widget.authService.isConfigured
                              ? 'Sign in to your account'
                              : 'Requires Firebase configuration',
                        ),
                        trailing: const Icon(Icons.arrow_forward_rounded),
                        onTap: _openLogin,
                      ),
                      Divider(
                        indent: 18,
                        endIndent: 18,
                        color: Theme.of(context).colorScheme.outline
                            .withValues(alpha: 0.45),
                      ),
                      ListTile(
                        leading: Icon(
                          Icons.person_add_alt_1_rounded,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        title: const Text('Create account'),
                        subtitle: Text(
                          widget.authService.isConfigured
                              ? 'Register with Firebase Authentication'
                              : 'Requires Firebase configuration',
                        ),
                        trailing: const Icon(Icons.arrow_forward_rounded),
                        onTap: _openRegister,
                      ),
                    ] else
                      ListTile(
                        leading: Icon(
                          Icons.logout_rounded,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        title: const Text('Logout'),
                        onTap: _signOut,
                      ),
                  ],
                ),
              ),
              if (!widget.authService.isConfigured) ...[
                const SizedBox(height: 10),
                Text(
                  '${widget.authService.configurationMessage} Your local vocabulary remains available.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 25),
              const SectionHeader(title: 'About'),
              const SizedBox(height: 11),
              AppGlassCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: Icon(
                    Icons.info_outline_rounded,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  title: const Text('LEXORA'),
                  subtitle: const Text(
                    'Contextual English vocabulary · 1.0.0+1',
                  ),
                  trailing: const Icon(Icons.arrow_forward_rounded),
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'LEXORA',
                    applicationVersion: '1.0.0+1',
                    applicationLegalese:
                        'Contextual English Vocabulary Explorer',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
