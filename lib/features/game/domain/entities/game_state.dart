import 'package:freezed_annotation/freezed_annotation.dart';

import 'game_board.dart';
import 'game_result.dart';
import 'move.dart';
import 'player.dart';

part 'game_state.freezed.dart';
part 'game_state.g.dart';

/// Represents the complete state of a game
@freezed
abstract class GameState with _$GameState {
  const GameState._();

  const factory GameState({
    required GameBoard board,
    required Player currentPlayer,
    required List<Move> moves,
    required GameResult result,
    required DateTime startedAt,
    DateTime? endedAt,
  }) = _GameState;

  factory GameState.fromJson(Map<String, dynamic> json) =>
      _$GameStateFromJson(json);

  /// Creates a new game with the given board size
  factory GameState.newGame(int boardSize) => GameState(
    board: GameBoard.empty(boardSize),
    currentPlayer: Player.x,
    moves: const [],
    result: const GameResult.ongoing(),
    startedAt: DateTime.now(),
  );

  /// Returns true if the game is still ongoing
  bool get isOngoing => result is GameResultOngoing;

  /// Returns the duration of the game
  Duration get duration {
    final end = endedAt ?? DateTime.now();
    return end.difference(startedAt);
  }
}
