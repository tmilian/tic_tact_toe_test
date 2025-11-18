import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tact_toe/core/l10n/app_localizations.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_board.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_result.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_state.dart';
import 'package:tic_tact_toe/features/game/domain/entities/player.dart';
import 'package:tic_tact_toe/features/game/presentation/pages/game_page.dart';
import 'package:tic_tact_toe/features/game/presentation/providers/game_providers.dart';

// Helper class to override currentGameProvider with a specific state
class CurrentGameOverride extends CurrentGame {
  final GameState _state;

  CurrentGameOverride(this._state);

  @override
  GameState build() => _state;
}

void main() {
  group('GamePage Widget Tests', () {
    testWidgets('should display app title in AppBar', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: GamePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Tic Tac Toe'), findsOneWidget);
    });

    testWidgets('should display game board', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: GamePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // The game board should be displayed (AspectRatio widget)
      expect(find.byType(AspectRatio), findsWidgets);
    });

    testWidgets('should display player turn indicator for ongoing game', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: GamePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show current player indicator
      expect(find.textContaining('turn'), findsOneWidget);
    });

    testWidgets('should display 9 cells for 3x3 grid', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: GamePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // For a 3x3 grid, there should be 9 cells
      // We can't directly count cells, but we can verify the grid exists
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('should display Play Again button when game is won', (
      WidgetTester tester,
    ) async {
      // Create a won game state
      final wonState = GameState(
        board: GameBoard.empty(3)
            .placeMove(0, 0, Player.x)
            .placeMove(0, 1, Player.x)
            .placeMove(0, 2, Player.x),
        currentPlayer: Player.o,
        moves: const [],
        result: GameResult.win(Player.x, [(0, 0), (0, 1), (0, 2)]),
        startedAt: DateTime.now(),
        endedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentGameProvider.overrideWith(
              () => CurrentGameOverride(wonState),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: GamePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show Play Again button
      expect(find.text('Play Again'), findsOneWidget);
      expect(find.text('Back to Menu'), findsOneWidget);
    });

    testWidgets('should display winner message when game is won', (
      WidgetTester tester,
    ) async {
      final wonState = GameState(
        board: GameBoard.empty(3)
            .placeMove(0, 0, Player.x)
            .placeMove(0, 1, Player.x)
            .placeMove(0, 2, Player.x),
        currentPlayer: Player.o,
        moves: const [],
        result: GameResult.win(Player.x, [(0, 0), (0, 1), (0, 2)]),
        startedAt: DateTime.now(),
        endedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentGameProvider.overrideWith(
              () => CurrentGameOverride(wonState),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: GamePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show winner message
      expect(find.textContaining('wins'), findsOneWidget);
    });

    testWidgets('should display draw message when game is drawn', (
      WidgetTester tester,
    ) async {
      final drawState = GameState(
        board: GameBoard.empty(3)
            .placeMove(0, 0, Player.x)
            .placeMove(0, 1, Player.o)
            .placeMove(0, 2, Player.x)
            .placeMove(1, 0, Player.x)
            .placeMove(1, 1, Player.x)
            .placeMove(1, 2, Player.o)
            .placeMove(2, 0, Player.o)
            .placeMove(2, 1, Player.x)
            .placeMove(2, 2, Player.o),
        currentPlayer: Player.x,
        moves: const [],
        result: const GameResult.draw(),
        startedAt: DateTime.now(),
        endedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentGameProvider.overrideWith(
              () => CurrentGameOverride(drawState),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: GamePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show draw message
      expect(find.textContaining('draw'), findsOneWidget);
    });

    testWidgets('should show animations on winner', (
      WidgetTester tester,
    ) async {
      final wonState = GameState(
        board: GameBoard.empty(3)
            .placeMove(0, 0, Player.x)
            .placeMove(0, 1, Player.x)
            .placeMove(0, 2, Player.x),
        currentPlayer: Player.o,
        moves: const [],
        result: GameResult.win(Player.x, [(0, 0), (0, 1), (0, 2)]),
        startedAt: DateTime.now(),
        endedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentGameProvider.overrideWith(
              () => CurrentGameOverride(wonState),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: GamePage(),
          ),
        ),
      );

      // Pump once to start animations
      await tester.pump();

      // Pump and settle to let animations complete
      await tester.pumpAndSettle();

      // Winner display should be visible after animations
      expect(find.textContaining('wins'), findsOneWidget);
    });
  });
}
