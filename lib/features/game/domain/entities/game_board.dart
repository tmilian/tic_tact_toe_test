import 'package:freezed_annotation/freezed_annotation.dart';

import 'player.dart';

part 'game_board.freezed.dart';
part 'game_board.g.dart';

/// Represents the game board state
@freezed
abstract class GameBoard with _$GameBoard {
  const GameBoard._();

  const factory GameBoard({
    required int size,
    required List<List<Player?>> cells,
  }) = _GameBoard;

  factory GameBoard.fromJson(Map<String, dynamic> json) =>
      _$GameBoardFromJson(json);

  /// Creates an empty board of the given size
  factory GameBoard.empty(int size) => GameBoard(
    size: size,
    cells: List.generate(size, (_) => List.filled(size, null)),
  );

  /// Returns true if the cell at [row], [col] is empty
  bool isCellEmpty(int row, int col) => cells[row][col] == null;

  /// Returns true if the board is completely filled
  bool get isFull {
    for (final row in cells) {
      for (final cell in row) {
        if (cell == null) return false;
      }
    }
    return true;
  }

  /// Returns a new board with the player placed at [row], [col]
  GameBoard placeMove(int row, int col, Player player) {
    final newCells = cells.map((row) => List<Player?>.from(row)).toList();
    newCells[row][col] = player;
    return copyWith(cells: newCells);
  }
}
