import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_board.dart';
import 'package:tic_tact_toe/features/game/domain/entities/player.dart';

void main() {
  group('GameBoard', () {
    group('GameBoard.empty()', () {
      test('should create 3x3 empty board', () {
        final board = GameBoard.empty(3);

        expect(board.size, 3);
        expect(board.cells.length, 3);
        expect(board.cells[0].length, 3);

        for (int row = 0; row < 3; row++) {
          for (int col = 0; col < 3; col++) {
            expect(board.cells[row][col], isNull);
          }
        }
      });

      test('should create 6x6 empty board', () {
        final board = GameBoard.empty(6);

        expect(board.size, 6);
        expect(board.cells.length, 6);
        expect(board.cells[0].length, 6);
      });

      test('should create 9x9 empty board', () {
        final board = GameBoard.empty(9);

        expect(board.size, 9);
        expect(board.cells.length, 9);
        expect(board.cells[0].length, 9);
      });
    });

    group('isCellEmpty()', () {
      test('should return true for empty cell', () {
        final board = GameBoard.empty(3);
        expect(board.isCellEmpty(0, 0), true);
        expect(board.isCellEmpty(1, 1), true);
        expect(board.isCellEmpty(2, 2), true);
      });

      test('should return false for occupied cell', () {
        final board = GameBoard.empty(3).placeMove(1, 1, Player.x);
        expect(board.isCellEmpty(1, 1), false);
      });

      test('should distinguish between different cells', () {
        final board = GameBoard.empty(3).placeMove(0, 0, Player.x);
        expect(board.isCellEmpty(0, 0), false);
        expect(board.isCellEmpty(0, 1), true);
        expect(board.isCellEmpty(1, 0), true);
      });
    });

    group('isFull', () {
      test('should return false for empty board', () {
        final board = GameBoard.empty(3);
        expect(board.isFull, false);
      });

      test('should return false for partially filled board', () {
        var board = GameBoard.empty(3);
        board = board.placeMove(0, 0, Player.x);
        board = board.placeMove(1, 1, Player.o);
        expect(board.isFull, false);
      });

      test('should return true for completely filled 3x3 board', () {
        var board = GameBoard.empty(3);
        for (int row = 0; row < 3; row++) {
          for (int col = 0; col < 3; col++) {
            board = board.placeMove(row, col, Player.x);
          }
        }
        expect(board.isFull, true);
      });

      test('should return false when one cell is empty', () {
        var board = GameBoard.empty(3);
        for (int row = 0; row < 3; row++) {
          for (int col = 0; col < 3; col++) {
            if (!(row == 2 && col == 2)) {
              board = board.placeMove(row, col, Player.x);
            }
          }
        }
        expect(board.isFull, false);
      });
    });

    group('placeMove()', () {
      test('should place player at specified position', () {
        final board = GameBoard.empty(3).placeMove(1, 2, Player.x);
        expect(board.cells[1][2], Player.x);
      });

      test('should place different players', () {
        var board = GameBoard.empty(3);
        board = board.placeMove(0, 0, Player.x);
        board = board.placeMove(1, 1, Player.o);

        expect(board.cells[0][0], Player.x);
        expect(board.cells[1][1], Player.o);
      });

      test('should return new instance (immutability)', () {
        final original = GameBoard.empty(3);
        final modified = original.placeMove(0, 0, Player.x);

        expect(identical(original, modified), false);
        expect(original.cells[0][0], isNull);
        expect(modified.cells[0][0], Player.x);
      });

      test('should not modify original board cells', () {
        final original = GameBoard.empty(3);
        final originalCells = original.cells;

        original.placeMove(0, 0, Player.x);

        expect(original.cells, originalCells);
        expect(original.cells[0][0], isNull);
      });

      test('should preserve other cells when placing move', () {
        var board = GameBoard.empty(3);
        board = board.placeMove(0, 0, Player.x);
        board = board.placeMove(2, 2, Player.o);

        expect(board.cells[0][0], Player.x);
        expect(board.cells[2][2], Player.o);
        expect(board.cells[1][1], isNull);
      });
    });

    group('equality', () {
      test('should be equal for same board state', () {
        final board1 = GameBoard.empty(3).placeMove(0, 0, Player.x);
        final board2 = GameBoard.empty(3).placeMove(0, 0, Player.x);

        expect(board1, equals(board2));
      });

      test('should not be equal for different board states', () {
        final board1 = GameBoard.empty(3).placeMove(0, 0, Player.x);
        final board2 = GameBoard.empty(3).placeMove(0, 1, Player.x);

        expect(board1, isNot(equals(board2)));
      });

      test('should not be equal for different sizes', () {
        final board1 = GameBoard.empty(3);
        final board2 = GameBoard.empty(6);

        expect(board1, isNot(equals(board2)));
      });
    });
  });
}
