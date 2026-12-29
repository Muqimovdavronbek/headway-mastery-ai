import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai_tutor/screens/ai_tutor_screen.dart';
import '../../features/games/screens/flashcards_game_screen.dart';
import '../../features/games/screens/games_hub_screen.dart';
import '../../features/games/screens/grammar_drills_screen.dart';
import '../../features/games/screens/match_pairs_game_screen.dart';
import '../../features/games/screens/mistake_vault_screen.dart';
import '../../features/games/screens/reading_practice_screen.dart';
import '../../features/games/screens/sentence_builder_screen.dart';
import '../../features/games/screens/speed_quiz_game_screen.dart';
import '../../features/games/screens/word_scramble_game_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/roadmap/screens/roadmap_screen.dart';
import '../../features/roadmap/screens/topic_classroom_screen.dart';
import '../../features/vocabulary/screens/vocabulary_screen.dart';
import '../widgets/scaffold_with_nav_bar.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

/// Declarative GoRouter configuration with a persistent 5-tab navigation shell.
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/roadmap',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/roadmap',
              builder: (context, state) => const RoadmapScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/games',
              builder: (context, state) => const GamesHubScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/ai-tutor',
              builder: (context, state) => const AiTutorScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/vocabulary',
              builder: (context, state) => const VocabularyScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    // Full-screen pushed routes (Classroom & Interactive Games)
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/topic/:id',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '1') ?? 1;
        return TopicClassroomScreen(topicId: id);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/games/flashcards',
      builder: (context, state) {
        final topicId = int.tryParse(state.uri.queryParameters['topicId'] ?? '');
        final book = int.tryParse(state.uri.queryParameters['book'] ?? '');
        return FlashcardsGameScreen(topicId: topicId, book: book);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/games/match-pairs',
      builder: (context, state) {
        final book = int.tryParse(state.uri.queryParameters['book'] ?? '');
        return MatchPairsGameScreen(book: book);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/games/speed-quiz',
      builder: (context, state) {
        final book = int.tryParse(state.uri.queryParameters['book'] ?? '');
        return SpeedQuizGameScreen(book: book);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/games/word-scramble',
      builder: (context, state) {
        final book = int.tryParse(state.uri.queryParameters['book'] ?? '');
        return WordScrambleGameScreen(book: book);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/games/sentence-builder',
      builder: (context, state) {
        final topicId = int.tryParse(state.uri.queryParameters['topicId'] ?? '');
        final book = int.tryParse(state.uri.queryParameters['book'] ?? '');
        return SentenceBuilderScreen(topicId: topicId, book: book);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/games/grammar-drills',
      builder: (context, state) {
        final topicId = int.tryParse(state.uri.queryParameters['topicId'] ?? '');
        final book = int.tryParse(state.uri.queryParameters['book'] ?? '');
        return GrammarDrillsScreen(topicId: topicId, book: book);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/games/reading',
      builder: (context, state) {
        final book = int.tryParse(state.uri.queryParameters['book'] ?? '');
        return ReadingPracticeScreen(initialBook: book);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/games/mistakes',
      builder: (context, state) => const MistakeVaultScreen(),
    ),
  ],
);
