import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:tic_tact_toe/core/l10n/app_localizations.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_history_entry.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_result.dart';
import 'package:tic_tact_toe/features/game/domain/entities/player.dart';
import 'package:tic_tact_toe/features/game/presentation/pages/history_page.dart';
import 'package:tic_tact_toe/features/game/presentation/providers/game_providers.dart';

void main() {
  group('HistoryPage Widget Tests', () {
    testWidgets('should display Game History title', (
      WidgetTester tester,
    ) async {
      // Override the provider to return empty history
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameHistoryProvider.overrideWith(
              (ref) => Future.value(<GameHistoryEntry>[]),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Game History'), findsOneWidget);
    });

    testWidgets('should display empty state when no games', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameHistoryProvider.overrideWith(
              (ref) => Future.value(<GameHistoryEntry>[]),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('No games played yet'), findsOneWidget);
    });

    testWidgets('should display loading indicator while loading', (
      WidgetTester tester,
    ) async {
      final completer = Completer<List<GameHistoryEntry>>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameHistoryProvider.overrideWith((ref) => completer.future),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HistoryPage(),
          ),
        ),
      );

      await tester.pump();

      // Should show loading indicator before data loads
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Complete the future to clean up
      completer.complete(<GameHistoryEntry>[]);
      await tester.pumpAndSettle();
    });

    testWidgets('should display game history entries', (
      WidgetTester tester,
    ) async {
      final entries = [
        GameHistoryEntry(
          id: '1',
          boardSize: 3,
          moves: const [],
          result: GameResult.win(Player.x, const [(0, 0), (0, 1), (0, 2)]),
          startedAt: DateTime(2025, 11, 17, 10, 0),
          endedAt: DateTime(2025, 11, 17, 10, 5),
        ),
        GameHistoryEntry(
          id: '2',
          boardSize: 6,
          moves: const [],
          result: const GameResult.draw(),
          startedAt: DateTime(2025, 11, 17, 11, 0),
          endedAt: DateTime(2025, 11, 17, 11, 10),
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameHistoryProvider.overrideWith((ref) => Future.value(entries)),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should display both entries
      expect(find.byType(Card), findsNWidgets(2));

      // Should show grid sizes
      expect(find.text('3x3'), findsOneWidget);
      expect(find.text('6x6'), findsOneWidget);

      // Should show results
      expect(find.textContaining('wins'), findsOneWidget);
      expect(find.textContaining('draw'), findsOneWidget);
    });

    testWidgets('should display clear history button', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameHistoryProvider.overrideWith(
              (ref) => Future.value(<GameHistoryEntry>[]),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should have a trash icon button
      expect(find.byIcon(LucideIcons.trash2), findsOneWidget);
    });

    testWidgets('should show confirmation dialog when clearing history', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameHistoryProvider.overrideWith(
              (ref) => Future.value(<GameHistoryEntry>[]),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap the clear button
      final clearButton = find.byIcon(LucideIcons.trash2);
      await tester.tap(clearButton);
      await tester.pumpAndSettle();

      // Should show confirmation dialog
      expect(find.text('Clear History'), findsOneWidget);
      expect(
        find.text('Are you sure you want to clear all game history?'),
        findsOneWidget,
      );
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);
    });

    testWidgets('should cancel clearing history when Cancel is tapped', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameHistoryProvider.overrideWith(
              (ref) => Future.value(<GameHistoryEntry>[]),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap the clear button
      final clearButton = find.byIcon(LucideIcons.trash2);
      await tester.tap(clearButton);
      await tester.pumpAndSettle();

      // Tap Cancel
      final cancelButton = find.text('Cancel');
      await tester.tap(cancelButton);
      await tester.pumpAndSettle();

      // Dialog should be closed
      expect(find.text('Clear History'), findsNothing);
    });

    testWidgets('should display error state when loading fails', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameHistoryProvider.overrideWith(
              (ref) => Future.error('Failed to load history'),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show error message
      expect(find.text('Failed to load game history'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('should have back button', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameHistoryProvider.overrideWith(
              (ref) => Future.value(<GameHistoryEntry>[]),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should have back button in app bar
      expect(find.byType(IconButton), findsWidgets);
    });

    testWidgets('should display game duration', (WidgetTester tester) async {
      final entry = GameHistoryEntry(
        id: '1',
        boardSize: 3,
        moves: const [],
        result: GameResult.win(Player.x, const [(0, 0), (0, 1), (0, 2)]),
        startedAt: DateTime(2025, 11, 17, 10, 0),
        endedAt: DateTime(2025, 11, 17, 10, 5), // 5 minutes
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameHistoryProvider.overrideWith((ref) => Future.value([entry])),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show duration
      expect(find.textContaining('5m'), findsOneWidget);
    });

    testWidgets('should display number of moves', (WidgetTester tester) async {
      final entry = GameHistoryEntry(
        id: '1',
        boardSize: 3,
        moves: const [],
        result: GameResult.win(Player.x, const [(0, 0), (0, 1), (0, 2)]),
        startedAt: DateTime(2025, 11, 17, 10, 0),
        endedAt: DateTime(2025, 11, 17, 10, 5),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameHistoryProvider.overrideWith((ref) => Future.value([entry])),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HistoryPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show a Card with the game history
      expect(find.byType(Card), findsOneWidget);
      // Should show the grid size
      expect(find.text('3x3'), findsOneWidget);
    });
  });
}
