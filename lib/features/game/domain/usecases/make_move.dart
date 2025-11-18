import '../entities/game_result.dart';
import '../entities/game_state.dart';
import '../entities/move.dart';
import '../entities/player.dart';
import 'check_winner.dart';

/// Use case for making a move on the board
class MakeMove {
  final CheckWinner _checkWinner;

  MakeMove(this._checkWinner);

  /// Makes a move at the specified position
  ///
  /// Returns the new game state after the move, or null if the move is invalid.
  GameState? call(GameState state, int row, int col) {
    // Check if game is still ongoing
    if (!state.isOngoing) return null;

    // Check if cell is empty
    if (!state.board.isCellEmpty(row, col)) return null;

    // Place the move
    final newBoard = state.board.placeMove(row, col, state.currentPlayer);

    // Create the move record
    final move = Move(
      player: state.currentPlayer,
      row: row,
      col: col,
      timestamp: DateTime.now(),
    );

    // Check for winner
    final result = _checkWinner(newBoard);

    // Switch player
    final nextPlayer =
        state.currentPlayer == Player.x ? Player.o : Player.x;

    // Determine if game ended
    final DateTime? endTime = switch (result) {
      GameResultOngoing() => null,
      _ => DateTime.now(),
    };

    // Create new state
    return state.copyWith(
      board: newBoard,
      currentPlayer: nextPlayer,
      moves: [...state.moves, move],
      result: result,
      endedAt: endTime,
    );
  }
}
