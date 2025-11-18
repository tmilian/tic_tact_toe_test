import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_board.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_result.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_state.dart';
import 'package:tic_tact_toe/features/game/domain/entities/player.dart';

void main() {
  group('GameState', () {
    group('GameState.newGame()', () {
      test('should create new game with empty board', () {
        final state = GameState.newGame(3);

        expect(state.board.size, 3);
        for (int row = 0; row < 3; row++) {
          for (int col = 0; col < 3; col++) {
            expect(state.board.cells[row][col], isNull);
          }
        }
      });

      test('should start with Player X', () {
        final state = GameState.newGame(3);
        expect(state.currentPlayer, Player.x);
      });

      test('should have empty moves list', () {
        final state = GameState.newGame(3);
        expect(state.moves, isEmpty);
      });

      test('should have ongoing result', () {
        final state = GameState.newGame(3);
        expect(state.result, const GameResult.ongoing());
      });

      test('should set startedAt to current time', () {
        final before = DateTime.now();
        final state = GameState.newGame(3);
        final after = DateTime.now();

        expect(state.startedAt.isAfter(before) || state.startedAt.isAtSameMomentAs(before), true);
        expect(state.startedAt.isBefore(after) || state.startedAt.isAtSameMomentAs(after), true);
      });

      test('should have null endedAt', () {
        final state = GameState.newGame(3);
        expect(state.endedAt, isNull);
      });

      test('should create different board sizes', () {
        final state3 = GameState.newGame(3);
        final state6 = GameState.newGame(6);
        final state9 = GameState.newGame(9);

        expect(state3.board.size, 3);
        expect(state6.board.size, 6);
        expect(state9.board.size, 9);
      });
    });

    group('isOngoing', () {
      test('should return true for ongoing game', () {
        final state = GameState.newGame(3);
        expect(state.isOngoing, true);
      });

      test('should return false for won game', () {
        final state = GameState(
          board: GameBoard.empty(3),
          currentPlayer: Player.o,
          moves: const [],
          result: GameResult.win(Player.x, [(0, 0), (0, 1), (0, 2)]),
          startedAt: DateTime.now(),
        );
        expect(state.isOngoing, false);
      });

      test('should return false for draw game', () {
        final state = GameState(
          board: GameBoard.empty(3),
          currentPlayer: Player.x,
          moves: const [],
          result: const GameResult.draw(),
          startedAt: DateTime.now(),
        );
        expect(state.isOngoing, false);
      });
    });

    group('duration', () {
      test('should calculate duration for ongoing game', () {
        final startTime = DateTime.now().subtract(const Duration(minutes: 5));
        final state = GameState(
          board: GameBoard.empty(3),
          currentPlayer: Player.x,
          moves: const [],
          result: const GameResult.ongoing(),
          startedAt: startTime,
        );

        final duration = state.duration;
        expect(duration.inMinutes, greaterThanOrEqualTo(5));
        expect(duration.inMinutes, lessThan(6));
      });

      test('should calculate duration for ended game', () {
        final startTime = DateTime.now().subtract(const Duration(minutes: 10));
        final endTime = DateTime.now().subtract(const Duration(minutes: 5));
        final state = GameState(
          board: GameBoard.empty(3),
          currentPlayer: Player.x,
          moves: const [],
          result: const GameResult.draw(),
          startedAt: startTime,
          endedAt: endTime,
        );

        final duration = state.duration;
        expect(duration.inMinutes, 5);
      });

      test('should return zero duration for instant game', () {
        final now = DateTime.now();
        final state = GameState(
          board: GameBoard.empty(3),
          currentPlayer: Player.x,
          moves: const [],
          result: const GameResult.draw(),
          startedAt: now,
          endedAt: now,
        );

        expect(state.duration.inSeconds, 0);
      });
    });

    group('copyWith', () {
      test('should create new instance with updated board', () {
        final original = GameState.newGame(3);
        final newBoard = original.board.placeMove(0, 0, Player.x);
        final modified = original.copyWith(board: newBoard);

        expect(modified.board, newBoard);
        expect(original.board, isNot(newBoard));
      });

      test('should preserve other fields when updating one', () {
        final original = GameState.newGame(3);
        final modified = original.copyWith(currentPlayer: Player.o);

        expect(modified.currentPlayer, Player.o);
        expect(modified.board, original.board);
        expect(modified.moves, original.moves);
        expect(modified.result, original.result);
      });
    });
  });
}
