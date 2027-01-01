// lib/features/notes/flashcards_screen.dart
// Study Flashcards parsed automatically from Q: / A: blocks across all notes.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/motion/mxcro_motion.dart';
import '../../core/motion/mxcro_skeleton.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import 'knowledge_utils.dart';
import 'notes_notifier.dart';

class FlashcardsScreen extends ConsumerStatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  ConsumerState<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends ConsumerState<FlashcardsScreen> {
  int _index = 0;
  bool _revealed = false;
  final Set<int> _mastered = <int>{};

  void _next(int total, {required bool markKnown}) {
    if (markKnown) _mastered.add(_index);
    setState(() {
      _revealed = false;
      _index = (_index + 1) % total;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final strings = ref.watch(appStringsProvider);
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons300.chevronLeft, color: tokens.accent),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          strings.flashcardsTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: notesAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(20),
          child: MxcroSkeletonCard(height: 220),
        ),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(20),
          child: MxcroInlineErrorBanner(message: 'Flashcards error: $e'),
        ),
        data: (notes) {
          final cards = KnowledgeUtils.extractFlashcards(notes);
          if (cards.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: MxcroEmptyState(
                  icon: LucideIcons300.layers,
                  title: 'No Q: / A: Flashcards found',
                  message:
                      'Add "Q: Your question" and "A: Your answer" lines inside any note (or use the / slash command) to study here.',
                ),
              ),
            );
          }

          final safeIdx = _index % cards.length;
          final card = cards[safeIdx];

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Text(
                          'CARD ${safeIdx + 1} / ${cards.length}',
                          style: MxcroTypography.mono(
                            color: tokens.accent,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Mastered: ${_mastered.length}',
                          style: MxcroTypography.mono(
                            color: MxcroColors.success,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: (safeIdx + 1) / cards.length,
                      minHeight: 4,
                      borderRadius: BorderRadius.circular(999),
                      backgroundColor: tokens.innerBorder,
                      valueColor: AlwaysStoppedAnimation<Color>(tokens.accent),
                    ),
                    const SizedBox(height: 22),

                    // Interactive Study Card
                    GestureDetector(
                      onTap: () => setState(() => _revealed = !_revealed),
                      child: MxcroDoubleBezelCard(
                        iridescentBorder: _revealed,
                        elevated: true,
                        padding: const EdgeInsets.all(28),
                        child: SizedBox(
                          width: double.infinity,
                          height: 260,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            switchInCurve: MxcroSprings.appleEase,
                            child: Column(
                              key: ValueKey('${safeIdx}_$_revealed'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: ShapeDecoration(
                                    color: _revealed
                                        ? MxcroColors.success
                                            .withValues(alpha: 0.16)
                                        : tokens.accentMuted,
                                    shape: const StadiumBorder(),
                                  ),
                                  child: Text(
                                    _revealed
                                        ? 'ANSWER · ${card.noteTitle}'
                                        : 'QUESTION · ${card.noteTitle}',
                                    style: MxcroTypography.mono(
                                      color: _revealed
                                          ? MxcroColors.success
                                          : tokens.accent,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Expanded(
                                  child: Center(
                                    child: SingleChildScrollView(
                                      child: Text(
                                        _revealed
                                            ? card.answer
                                            : card.question,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium,
                                      ),
                                    ),
                                  ),
                                ),
                                Text(
                                  _revealed
                                      ? 'Tap to see question'
                                      : 'Tap card to reveal answer',
                                  style: MxcroTypography.mono(
                                    color: tokens.textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        MxcroPillButton(
                          label: 'Review Again',
                          primary: false,
                          leadingIcon: LucideIcons300.rotateCcw,
                          onPressed: () => _next(cards.length, markKnown: false),
                        ),
                        MxcroPillButton(
                          label: 'Got It',
                          leadingIcon: LucideIcons300.check,
                          onPressed: () => _next(cards.length, markKnown: true),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
