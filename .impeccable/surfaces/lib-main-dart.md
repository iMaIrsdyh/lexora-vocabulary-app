---
version: 1
slug: "lib-main-dart"
primary_target: "lib/main.dart"
related_targets: []
---

Scope: Full LEXORA Flutter application: first-run welcome, Home, Explore, Word Detail, My Vocabulary, Vocabulary Practice, Profile & Settings, Login, and Register.
Mode: Operate.
Audience: English learners expanding vocabulary with self-guided dictionary lookup, saved words, personal context, and review.
Job: Discover a useful English word, understand its real dictionary context, save it, and practice it later.
Proof: Live DictionaryService results, actual SQLite saved vocabulary and notes, persisted theme choice, and honest Firebase availability.
Constraints: Preserve existing provider/service/model contracts and data; use the requested supplied visual reference without importing its AI tutor or voice features; keep a coordinated light theme and default new installs to dark; show Welcome only on first launch; never imply audio playback, history, progress, or authentication that is not implemented.

## Direction contract

### THESIS
LEXORA turns each real dictionary lookup into a vivid, personal word object: the category-default dashboard grid gives way to one clear search, one word in focus, and a quiet path from discovery to recall.

### OWN-WORLD
Obsidian and charcoal carry the canvas; deep burgundy carries the content; crimson marks primary action; coral is reserved for selected states and the featured word. Hairline platinum borders, warm-white type, compact glass-like panels, layered gradients, and one localized radial glow borrow the reference's cinematic lighting without making every surface luminous. Use Material 3 behavior, consistent rounded geometry, and no costly ambient blur.

### STORY
The learner arrives at a considered Welcome, enters a focused Home, searches the live dictionary, and moves from a clear result to its complete details. Saving turns that real entry into a local collection item; personal notes and flashcards make the saved collection useful later. Explore shows only the latest submitted query's state. Profile reports guest/auth status honestly and keeps the selected appearance persistent.

### FIRST VIEWPORT
On a compact phone, Home opens with the LEXORA mark and profile shortcut, a brief greeting, the large “Master Every Word.” headline, one-line supporting copy, and a prominent full-width search field. Beneath it, a single broad WORD SPOTLIGHT uses the first saved real entry; with no saved entry, it invites the learner to Explore instead of fabricating a featured word. A slim category row follows. Keep the four labeled destinations in a rounded, floating Material 3 navigation surface that reserves its own layout space.

### FORM
seed: none (pinned). The user pins the replacement world with “LEXORA — Futuristic Luxury Vocabulary Experience,” names its dark cinematic crimson/coral direction, and specifies the first-run welcome and complete Home information hierarchy in the supplied brief. Build code-first: this is an Operate surface and the brief fixes the composition and function.

### FINISH
unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
