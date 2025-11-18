import 'package:freezed_annotation/freezed_annotation.dart';

part 'player.freezed.dart';
part 'player.g.dart';

/// Represents a player in the game
@freezed
abstract class Player with _$Player {
  const factory Player({
    required String id,
    required String symbol,
    required String name,
  }) = _Player;

  factory Player.fromJson(Map<String, dynamic> json) => _$PlayerFromJson(json);

  /// Player X (first player)
  static const x = Player(id: 'x', symbol: 'X', name: 'Player X');

  /// Player O (second player)
  static const o = Player(id: 'o', symbol: 'O', name: 'Player O');
}
