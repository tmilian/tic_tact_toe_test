import 'package:freezed_annotation/freezed_annotation.dart';

import 'player.dart';

part 'move.freezed.dart';
part 'move.g.dart';

/// Represents a single move in the game
@freezed
abstract class Move with _$Move {
  const factory Move({
    required Player player,
    required int row,
    required int col,
    required DateTime timestamp,
  }) = _Move;

  factory Move.fromJson(Map<String, dynamic> json) => _$MoveFromJson(json);
}
