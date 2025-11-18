import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_result.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_state.dart';
import 'package:tic_tact_toe/features/game/domain/entities/player.dart';
import 'package:tic_tact_toe/features/game/domain/usecases/check_winner.dart';
import 'package:tic_tact_toe/features/game/domain/usecases/make_move.dart';

void main() {
  late MakeMove makeMove;
  late CheckWinner checkWinner;

  setUp(() {
    checkWinner = CheckWinner();
    makeMove = MakeMove(checkWinner);
  });

  group('MakeMove', () {
    group('valid moves', () {
      test('should place move and switch to next player', () {
        final state = GameState.newGame(3);
        expect(state.currentPlayer, Player.x);

        final newState = makeMove(state, 0, 0);

        expect(newState, isNotNull);
        expect(newState!.currentPlayer, Player.o);
        expect(newState.board.cells[0][0], Player.x);
      });

      test('should record move in moves list', () {
        final state = GameState.newGame(3);
        final newState = makeMove(state, 1, 2);

        expect(newState, isNotNull);
        expect(newState!.moves.length, 1);
        expect(newState.moves.first.player, Player.x);
        expect(newState.moves.first.row, 1);
        expect(newState.moves.first.col, 2);
      });

      test('should accumulate moves', () {
        var state = GameState.newGame(3);
        state = makeMove(state, 0, 0)!;
        state = makeMove(state, 1, 1)!;
        state = makeMove(state, 2, 2)!;

        expect(state.moves.length, 3);
        expect(state.moves[0].player, Player.x);
        expect(state.moves[1].player, Player.o);
        expect(state.moves[2].player, Player.x);
      });

      test('should alternate between players', () {
        var state = GameState.newGame(3);
        expect(state.currentPlayer, Player.x);

        state = makeMove(state, 0, 0)!;
        expect(state.currentPlayer, Player.o);

        state = makeMove(state, 0, 1)!;
        expect(state.currentPlayer, Player.x);

        state = makeMove(state, 0, 2)!;
        expect(state.currentPlayer, Player.o);
      });

      test('should keep game ongoing when no winner', () {
        final state = GameState.newGame(3);
        final newState = makeMove(state, 0, 0);

        expect(newState!.result, const GameResult.ongoing());
        expect(newState.isOngoing, true);
        expect(newState.endedAt, isNull);
      });

      test('should detect win and set endedAt', () {
        var state = GameState.newGame(3);
        // X wins in first row
        state = makeMove(state, 0, 0)!; // X
        state = makeMove(state, 1, 0)!; // O
        state = makeMove(state, 0, 1)!; // X
        state = makeMove(state, 1, 1)!; // O
        state = makeMove(state, 0, 2)!; // X wins

        expect(state.result, isA<GameResultWin>());
        expect((state.result as GameResultWin).winner, Player.x);
        expect(state.isOngoing, false);
        expect(state.endedAt, isNotNull);
      });

      test('should detect draw and set endedAt', () {
        var state = GameState.newGame(3);
        // X O X
        // X X O
        // O X O
        state = makeMove(state, 0, 0)!; // X
        state = makeMove(state, 0, 1)!; // O
        state = makeMove(state, 0, 2)!; // X
        state = makeMove(state, 1, 2)!; // O
        state = makeMove(state, 1, 0)!; // X
        state = makeMove(state, 2, 0)!; // O
        state = makeMove(state, 1, 1)!; // X
        state = makeMove(state, 2, 2)!; // O
        state = makeMove(state, 2, 1)!; // X - draw

        expect(state.result, const GameResult.draw());
        expect(state.isOngoing, false);
        expect(state.endedAt, isNotNull);
      });
    });

    group('invalid moves', () {
      test('should return null when cell is already occupied', () {
        var state = GameState.newGame(3);
        state = makeMove(state, 0, 0)!;

        final result = makeMove(state, 0, 0);
        expect(result, isNull);
      });

      test('should return null when game is already won', () {
        var state = GameState.newGame(3);
        // X wins
        state = makeMove(state, 0, 0)!; // X
        state = makeMove(state, 1, 0)!; // O
        state = makeMove(state, 0, 1)!; // X
        state = makeMove(state, 1, 1)!; // O
        state = makeMove(state, 0, 2)!; // X wins

        final result = makeMove(state, 2, 2);
        expect(result, isNull);
      });

      test('should return null when game is draw', () {
        var state = GameState.newGame(3);
        // Fill board to draw
        state = makeMove(state, 0, 0)!; // X
        state = makeMove(state, 0, 1)!; // O
        state = makeMove(state, 0, 2)!; // X
        state = makeMove(state, 1, 2)!; // O
        state = makeMove(state, 1, 0)!; // X
        state = makeMove(state, 2, 0)!; // O
        state = makeMove(state, 1, 1)!; // X
        state = makeMove(state, 2, 2)!; // O
        state = makeMove(state, 2, 1)!; // X - draw

        final result = makeMove(state, 0, 0);
        expect(result, isNull);
      });
    });

    group('immutability', () {
      test('should not modify original state', () {
        final originalState = GameState.newGame(3);
        final originalBoard = originalState.board;

        makeMove(originalState, 0, 0);

        expect(originalState.board, originalBoard);
        expect(originalState.board.cells[0][0], isNull);
        expect(originalState.moves.isEmpty, true);
      });

      test('should not modify original moves list', () {
        var state = GameState.newGame(3);
        state = makeMove(state, 0, 0)!;
        final originalMoves = state.moves;

        makeMove(state, 1, 1);

        expect(state.moves, originalMoves);
        expect(state.moves.length, 1);
      });
    });

    group('different grid sizes', () {
      test('should work with 6x6 grid', () {
        var state = GameState.newGame(6);
        state = makeMove(state, 5, 5)!;

        expect(state.board.cells[5][5], Player.x);
        expect(state.currentPlayer, Player.o);
      });

      test('should work with 9x9 grid', () {
        var state = GameState.newGame(9);
        state = makeMove(state, 8, 8)!;

        expect(state.board.cells[8][8], Player.x);
        expect(state.currentPlayer, Player.o);
      });

      test('should detect win in 6x6 grid', () {
        var state = GameState.newGame(6);
        // X wins in first row (needs all 6)
        for (int col = 0; col < 6; col++) {
          if (col % 2 == 0) {
            state = makeMove(state, 0, col)!; // X
          } else {
            state = makeMove(state, 1, col)!; // O
          }
        }
        // Board after these moves:
        // X has 0,0 | 0,2 | 0,4
        // O has 1,1 | 1,3 | 1,5
        // We need X to complete the row
        state = makeMove(state, 0, 1)!; // X at 0,1
        state = makeMove(state, 2, 0)!; // O
        state = makeMove(state, 0, 3)!; // X at 0,3
        state = makeMove(state, 2, 1)!; // O
        state = makeMove(state, 0, 5)!; // X wins at 0,5

        expect(state.result, isA<GameResultWin>());
        expect((state.result as GameResultWin).winner, Player.x);
      });
    });
  });
}
