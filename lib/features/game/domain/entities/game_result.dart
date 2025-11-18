import 'package:freezed_annotation/freezed_annotation.dart';

import 'player.dart';

part 'game_result.freezed.dart';
part 'game_result.g.dart';

/// Represents the result of a game
@freezed
sealed class GameResult with _$GameResult {
  const factory GameResult.ongoing() = GameResultOngoing;
  const factory GameResult.win(
    Player winner,
    List<(int, int)> winningCells,
  ) = GameResultWin;
  const factory GameResult.draw() = GameResultDraw;

  factory GameResult.fromJson(Map<String, dynamic> json) =>
      _$GameResultFromJson(json);
}
