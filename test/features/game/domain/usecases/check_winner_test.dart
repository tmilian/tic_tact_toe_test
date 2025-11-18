import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_board.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_result.dart';
import 'package:tic_tact_toe/features/game/domain/entities/player.dart';
import 'package:tic_tact_toe/features/game/domain/usecases/check_winner.dart';

void main() {
  late CheckWinner checkWinner;

  setUp(() {
    checkWinner = CheckWinner();
  });

  group('CheckWinner', () {
    group('3x3 grid', () {
      test('should return ongoing when board is empty', () {
        final board = GameBoard.empty(3);
        final result = checkWinner(board);
        expect(result, const GameResult.ongoing());
      });

      test('should return ongoing when no winner and board not full', () {
        final board = GameBoard.empty(3).placeMove(0, 0, Player.x);
        final result = checkWinner(board);
        expect(result, const GameResult.ongoing());
      });

      test('should detect Player X win in first row', () {
        var board = GameBoard.empty(3);
        board = board.placeMove(0, 0, Player.x);
        board = board.placeMove(0, 1, Player.x);
        board = board.placeMove(0, 2, Player.x);

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        final win = result as GameResultWin;
        expect(win.winner, Player.x);
        expect(win.winningCells, [(0, 0), (0, 1), (0, 2)]);
      });

      test('should detect Player O win in second row', () {
        var board = GameBoard.empty(3);
        board = board.placeMove(1, 0, Player.o);
        board = board.placeMove(1, 1, Player.o);
        board = board.placeMove(1, 2, Player.o);

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        final win = result as GameResultWin;
        expect(win.winner, Player.o);
        expect(win.winningCells, [(1, 0), (1, 1), (1, 2)]);
      });

      test('should detect Player X win in third row', () {
        var board = GameBoard.empty(3);
        board = board.placeMove(2, 0, Player.x);
        board = board.placeMove(2, 1, Player.x);
        board = board.placeMove(2, 2, Player.x);

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        final win = result as GameResultWin;
        expect(win.winner, Player.x);
        expect(win.winningCells, [(2, 0), (2, 1), (2, 2)]);
      });

      test('should detect Player X win in first column', () {
        var board = GameBoard.empty(3);
        board = board.placeMove(0, 0, Player.x);
        board = board.placeMove(1, 0, Player.x);
        board = board.placeMove(2, 0, Player.x);

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        final win = result as GameResultWin;
        expect(win.winner, Player.x);
        expect(win.winningCells, [(0, 0), (1, 0), (2, 0)]);
      });

      test('should detect Player O win in second column', () {
        var board = GameBoard.empty(3);
        board = board.placeMove(0, 1, Player.o);
        board = board.placeMove(1, 1, Player.o);
        board = board.placeMove(2, 1, Player.o);

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        final win = result as GameResultWin;
        expect(win.winner, Player.o);
        expect(win.winningCells, [(0, 1), (1, 1), (2, 1)]);
      });

      test('should detect Player X win in third column', () {
        var board = GameBoard.empty(3);
        board = board.placeMove(0, 2, Player.x);
        board = board.placeMove(1, 2, Player.x);
        board = board.placeMove(2, 2, Player.x);

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        final win = result as GameResultWin;
        expect(win.winner, Player.x);
        expect(win.winningCells, [(0, 2), (1, 2), (2, 2)]);
      });

      test('should detect Player X win in main diagonal', () {
        var board = GameBoard.empty(3);
        board = board.placeMove(0, 0, Player.x);
        board = board.placeMove(1, 1, Player.x);
        board = board.placeMove(2, 2, Player.x);

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        final win = result as GameResultWin;
        expect(win.winner, Player.x);
        expect(win.winningCells, [(0, 0), (1, 1), (2, 2)]);
      });

      test('should detect Player O win in anti diagonal', () {
        var board = GameBoard.empty(3);
        board = board.placeMove(0, 2, Player.o);
        board = board.placeMove(1, 1, Player.o);
        board = board.placeMove(2, 0, Player.o);

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        final win = result as GameResultWin;
        expect(win.winner, Player.o);
        expect(win.winningCells, [(0, 2), (1, 1), (2, 0)]);
      });

      test('should return draw when board is full with no winner', () {
        // X O X
        // X X O
        // O X O
        var board = GameBoard.empty(3);
        board = board.placeMove(0, 0, Player.x);
        board = board.placeMove(0, 1, Player.o);
        board = board.placeMove(0, 2, Player.x);
        board = board.placeMove(1, 0, Player.x);
        board = board.placeMove(1, 1, Player.x);
        board = board.placeMove(1, 2, Player.o);
        board = board.placeMove(2, 0, Player.o);
        board = board.placeMove(2, 1, Player.x);
        board = board.placeMove(2, 2, Player.o);

        final result = checkWinner(board);
        expect(result, const GameResult.draw());
      });
    });

    group('6x6 grid', () {
      test('should detect Player X win in first row', () {
        var board = GameBoard.empty(6);
        for (int col = 0; col < 6; col++) {
          board = board.placeMove(0, col, Player.x);
        }

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        expect((result as GameResultWin).winner, Player.x);
      });

      test('should detect Player O win in main diagonal', () {
        var board = GameBoard.empty(6);
        for (int i = 0; i < 6; i++) {
          board = board.placeMove(i, i, Player.o);
        }

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        expect((result as GameResultWin).winner, Player.o);
      });

      test('should detect Player X win in anti diagonal', () {
        var board = GameBoard.empty(6);
        for (int i = 0; i < 6; i++) {
          board = board.placeMove(i, 5 - i, Player.x);
        }

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        expect((result as GameResultWin).winner, Player.x);
      });

      test('should return ongoing when partial row filled', () {
        var board = GameBoard.empty(6);
        board = board.placeMove(0, 0, Player.x);
        board = board.placeMove(0, 1, Player.x);
        board = board.placeMove(0, 2, Player.x);

        final result = checkWinner(board);
        expect(result, const GameResult.ongoing());
      });
    });

    group('9x9 grid', () {
      test('should detect Player X win in first column', () {
        var board = GameBoard.empty(9);
        for (int row = 0; row < 9; row++) {
          board = board.placeMove(row, 0, Player.x);
        }

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        expect((result as GameResultWin).winner, Player.x);
      });

      test('should detect Player O win in last row', () {
        var board = GameBoard.empty(9);
        for (int col = 0; col < 9; col++) {
          board = board.placeMove(8, col, Player.o);
        }

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        expect((result as GameResultWin).winner, Player.o);
      });

      test('should detect Player X win in main diagonal', () {
        var board = GameBoard.empty(9);
        for (int i = 0; i < 9; i++) {
          board = board.placeMove(i, i, Player.x);
        }

        final result = checkWinner(board);
        expect(result, isA<GameResultWin>());
        expect((result as GameResultWin).winner, Player.x);
      });

      test('should return ongoing when diagonal incomplete', () {
        var board = GameBoard.empty(9);
        for (int i = 0; i < 8; i++) {
          board = board.placeMove(i, i, Player.x);
        }
        // Last diagonal cell empty

        final result = checkWinner(board);
        expect(result, const GameResult.ongoing());
      });
    });
  });
}
