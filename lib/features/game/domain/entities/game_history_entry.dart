import 'package:freezed_annotation/freezed_annotation.dart';

import 'game_result.dart';
import 'move.dart';

part 'game_history_entry.freezed.dart';
part 'game_history_entry.g.dart';

/// Represents a completed game entry in history
@freezed
abstract class GameHistoryEntry with _$GameHistoryEntry {
  const factory GameHistoryEntry({
    required String id,
    required int boardSize,
    required List<Move> moves,
    required GameResult result,
    required DateTime startedAt,
    required DateTime endedAt,
  }) = _GameHistoryEntry;

  factory GameHistoryEntry.fromJson(Map<String, dynamic> json) =>
      _$GameHistoryEntryFromJson(json);
}
