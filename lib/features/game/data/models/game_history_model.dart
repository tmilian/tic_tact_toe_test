import 'package:hive_ce/hive.dart';

import '../../domain/entities/game_history_entry.dart';
import '../../domain/entities/game_result.dart';
import '../../domain/entities/move.dart';
import '../../domain/entities/player.dart';

part 'game_history_model.g.dart';

/// Hive model for game history entry
@HiveType(typeId: 0)
class GameHistoryModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int boardSize;

  @HiveField(2)
  final List<MoveModel> moves;

  @HiveField(3)
  final String resultType;

  @HiveField(4)
  final String? winnerId;

  @HiveField(5)
  final DateTime startedAt;

  @HiveField(6)
  final DateTime endedAt;

  @HiveField(7)
  final List<int>? winningCellsFlat;

  GameHistoryModel({
    required this.id,
    required this.boardSize,
    required this.moves,
    required this.resultType,
    this.winnerId,
    required this.startedAt,
    required this.endedAt,
    this.winningCellsFlat,
  });

  /// Converts from domain entity to Hive model
  factory GameHistoryModel.fromEntity(GameHistoryEntry entry) {
    final (resultType, winnerId, winningCells) = switch (entry.result) {
      GameResultOngoing() => ('ongoing', null, null),
      GameResultWin(:final winner, :final winningCells) => (
        'win',
        winner.id,
        winningCells,
      ),
      GameResultDraw() => ('draw', null, null),
    };

    // Flatten winning cells to store in Hive: [row1, col1, row2, col2, ...]
    List<int>? flatCells;
    if (winningCells != null) {
      flatCells = [];
      for (final cell in winningCells) {
        flatCells.add(cell.$1);
        flatCells.add(cell.$2);
      }
    }

    return GameHistoryModel(
      id: entry.id,
      boardSize: entry.boardSize,
      moves: entry.moves.map(MoveModel.fromEntity).toList(),
      resultType: resultType,
      winnerId: winnerId,
      startedAt: entry.startedAt,
      endedAt: entry.endedAt,
      winningCellsFlat: flatCells,
    );
  }

  /// Converts to domain entity
  GameHistoryEntry toEntity() {
    // Unflatten winning cells: [row1, col1, row2, col2, ...] -> [(row1, col1), ...]
    List<(int, int)>? winningCells;
    if (winningCellsFlat != null && winningCellsFlat!.length >= 2) {
      winningCells = [];
      for (int i = 0; i < winningCellsFlat!.length; i += 2) {
        winningCells.add((winningCellsFlat![i], winningCellsFlat![i + 1]));
      }
    }

    final GameResult result = switch (resultType) {
      'win' when winnerId == 'x' =>
        GameResult.win(Player.x, winningCells ?? const []),
      'win' when winnerId == 'o' =>
        GameResult.win(Player.o, winningCells ?? const []),
      'draw' => const GameResult.draw(),
      _ => const GameResult.ongoing(),
    };

    return GameHistoryEntry(
      id: id,
      boardSize: boardSize,
      moves: moves.map((m) => m.toEntity()).toList(),
      result: result,
      startedAt: startedAt,
      endedAt: endedAt,
    );
  }
}

/// Hive model for a move
@HiveType(typeId: 1)
class MoveModel {
  @HiveField(0)
  final String playerId;

  @HiveField(1)
  final int row;

  @HiveField(2)
  final int col;

  @HiveField(3)
  final DateTime timestamp;

  MoveModel({
    required this.playerId,
    required this.row,
    required this.col,
    required this.timestamp,
  });

  factory MoveModel.fromEntity(Move move) => MoveModel(
        playerId: move.player.id,
        row: move.row,
        col: move.col,
        timestamp: move.timestamp,
      );

  Move toEntity() => Move(
        player: playerId == 'x' ? Player.x : Player.o,
        row: row,
        col: col,
        timestamp: timestamp,
      );
}
