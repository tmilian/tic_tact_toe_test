import '../entities/game_board.dart';
import '../entities/game_result.dart';
import '../entities/player.dart';

/// Use case for checking if there's a winner on the board
class CheckWinner {
  /// Checks the board for a winner
  ///
  /// Returns [GameResult.win] if there's a winner,
  /// [GameResult.draw] if the board is full with no winner,
  /// or [GameResult.ongoing] if the game continues.
  GameResult call(GameBoard board) {
    final size = board.size;
    final cells = board.cells;

    // Check rows
    for (int row = 0; row < size; row++) {
      final winner = _checkLine(cells[row]);
      if (winner != null) {
        final winningCells = List.generate(size, (col) => (row, col));
        return GameResult.win(winner, winningCells);
      }
    }

    // Check columns
    for (int col = 0; col < size; col++) {
      final column = List.generate(size, (row) => cells[row][col]);
      final winner = _checkLine(column);
      if (winner != null) {
        final winningCells = List.generate(size, (row) => (row, col));
        return GameResult.win(winner, winningCells);
      }
    }

    // Check main diagonal
    final mainDiagonal = List.generate(size, (i) => cells[i][i]);
    final mainWinner = _checkLine(mainDiagonal);
    if (mainWinner != null) {
      final winningCells = List.generate(size, (i) => (i, i));
      return GameResult.win(mainWinner, winningCells);
    }

    // Check anti diagonal
    final antiDiagonal = List.generate(size, (i) => cells[i][size - 1 - i]);
    final antiWinner = _checkLine(antiDiagonal);
    if (antiWinner != null) {
      final winningCells = List.generate(size, (i) => (i, size - 1 - i));
      return GameResult.win(antiWinner, winningCells);
    }

    // Check for draw
    if (board.isFull) {
      return const GameResult.draw();
    }

    return const GameResult.ongoing();
  }

  /// Checks if all cells in a line belong to the same player
  Player? _checkLine(List<Player?> line) {
    if (line.isEmpty) return null;

    final first = line.first;
    if (first == null) return null;

    for (final cell in line) {
      if (cell != first) return null;
    }

    return first;
  }
}
