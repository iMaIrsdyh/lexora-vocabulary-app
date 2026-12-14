# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

English learners who want to expand practical vocabulary through dictionary lookup and personal review.

## Product Purpose

LEXORA helps learners explore English words, understand their meanings in context, save useful vocabulary, add personal notes, and review saved words with flashcards.

## Positioning

Dictionary API results can be kept as a private SQLite vocabulary collection with learner-authored context notes and local flashcard practice.

## Operating Context

Learners search a word while studying, inspect its definitions and examples, save it for later, and revisit saved words in a self-guided practice session. Theme preference persists between launches.

## Capabilities and Constraints

- Dictionary lookups use DictionaryService and the public Dictionary API; lookup requires an internet connection.
- Vocabulary and personal context notes are stored locally through SQLite and VocabularyProvider.
- Appearance preferences use SharedPreferences and AppSettingsProvider.
- Firebase Authentication entry points exist, but Firebase is not initialized or configured in the project; login, registration, and logout must report this limitation rather than simulate success.
- WordEntry can contain pronunciation audio URLs, but the app does not play audio.
- There is no AI tutor, search-history feature, or measured learning-progress data.
- Category selections are search presets, not a separate curated dictionary catalog.

## Brand Commitments

- Keep the LEXORA name and English vocabulary-learning purpose.
- The requested replacement identity is a mature, futuristic luxury experience with an obsidian/crimson palette and restrained coral illumination.

## Evidence on Hand

- Product behavior and data contracts: `lib/models/word_entry.dart`, `lib/services/dictionary_service.dart`, `lib/services/local_database_service.dart`, and the providers under `lib/providers/`.
- No local logo or illustration assets are present under `assets/`.
- The supplied visual reference is a three-screen mobile UI concept; its AI tutor, voice assistant, and unrelated practice features are not part of LEXORA.

## Product Principles

- Present real dictionary data as returned; do not invent meanings, progress, history, or AI behavior.
- Keep saved words and personal notes local and under the learner's control.
- Make lookup, saving, and review understandable without requiring account setup.
- Be transparent when network or Firebase configuration limits an action.

## Accessibility & Inclusion

Use readable contrast, support system text scaling, and preserve Android touch-target and system-navigation expectations.
