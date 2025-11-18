import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tact_toe/features/game/data/models/game_history_model.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_history_entry.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_result.dart';
import 'package:tic_tact_toe/features/game/domain/entities/move.dart';
import 'package:tic_tact_toe/features/game/domain/entities/player.dart';

void main() {
  group('GameHistoryModel', () {
    group('fromEntity', () {
      test('should convert win result with Player X', () {
        final entry = GameHistoryEntry(
          id: '123',
          boardSize: 3,
          moves: const [],
          result: GameResult.win(Player.x, [(0, 0), (0, 1), (0, 2)]),
          startedAt: DateTime(2025, 11, 17, 10, 0),
          endedAt: DateTime(2025, 11, 17, 10, 5),
        );

        final model = GameHistoryModel.fromEntity(entry);

        expect(model.id, '123');
        expect(model.boardSize, 3);
        expect(model.resultType, 'win');
        expect(model.winnerId, 'x');
        expect(model.winningCellsFlat, [0, 0, 0, 1, 0, 2]);
        expect(model.startedAt, DateTime(2025, 11, 17, 10, 0));
        expect(model.endedAt, DateTime(2025, 11, 17, 10, 5));
      });

      test('should convert win result with Player O', () {
        final entry = GameHistoryEntry(
          id: '456',
          boardSize: 6,
          moves: const [],
          result: GameResult.win(Player.o, [(1, 0), (1, 1), (1, 2), (1, 3), (1, 4), (1, 5)]),
          startedAt: DateTime(2025, 11, 17),
          endedAt: DateTime(2025, 11, 17),
        );

        final model = GameHistoryModel.fromEntity(entry);

        expect(model.resultType, 'win');
        expect(model.winnerId, 'o');
        expect(model.winningCellsFlat, [1, 0, 1, 1, 1, 2, 1, 3, 1, 4, 1, 5]);
      });

      test('should convert draw result', () {
        final entry = GameHistoryEntry(
          id: '789',
          boardSize: 9,
          moves: const [],
          result: const GameResult.draw(),
          startedAt: DateTime(2025, 11, 17),
          endedAt: DateTime(2025, 11, 17),
        );

        final model = GameHistoryModel.fromEntity(entry);

        expect(model.resultType, 'draw');
        expect(model.winnerId, isNull);
      });

      test('should convert moves list', () {
        final moves = [
          Move(
            player: Player.x,
            row: 0,
            col: 0,
            timestamp: DateTime(2025, 11, 17, 10, 0, 1),
          ),
          Move(
            player: Player.o,
            row: 1,
            col: 1,
            timestamp: DateTime(2025, 11, 17, 10, 0, 2),
          ),
        ];

        final entry = GameHistoryEntry(
          id: '999',
          boardSize: 3,
          moves: moves,
          result: const GameResult.draw(),
          startedAt: DateTime(2025, 11, 17),
          endedAt: DateTime(2025, 11, 17),
        );

        final model = GameHistoryModel.fromEntity(entry);

        expect(model.moves.length, 2);
        expect(model.moves[0].playerId, 'x');
        expect(model.moves[0].row, 0);
        expect(model.moves[0].col, 0);
        expect(model.moves[1].playerId, 'o');
        expect(model.moves[1].row, 1);
        expect(model.moves[1].col, 1);
      });
    });

    group('toEntity', () {
      test('should convert win with Player X', () {
        final model = GameHistoryModel(
          id: '123',
          boardSize: 3,
          moves: const [],
          resultType: 'win',
          winnerId: 'x',
          startedAt: DateTime(2025, 11, 17, 10, 0),
          endedAt: DateTime(2025, 11, 17, 10, 5),
        );

        final entity = model.toEntity();

        expect(entity.id, '123');
        expect(entity.boardSize, 3);
        expect(entity.result, isA<GameResultWin>());
        expect((entity.result as GameResultWin).winner, Player.x);
        expect(entity.startedAt, DateTime(2025, 11, 17, 10, 0));
        expect(entity.endedAt, DateTime(2025, 11, 17, 10, 5));
      });

      test('should convert win with Player O', () {
        final model = GameHistoryModel(
          id: '456',
          boardSize: 6,
          moves: const [],
          resultType: 'win',
          winnerId: 'o',
          startedAt: DateTime(2025, 11, 17),
          endedAt: DateTime(2025, 11, 17),
        );

        final entity = model.toEntity();

        expect(entity.result, isA<GameResultWin>());
        expect((entity.result as GameResultWin).winner, Player.o);
      });

      test('should convert draw result', () {
        final model = GameHistoryModel(
          id: '789',
          boardSize: 9,
          moves: const [],
          resultType: 'draw',
          winnerId: null,
          startedAt: DateTime(2025, 11, 17),
          endedAt: DateTime(2025, 11, 17),
        );

        final entity = model.toEntity();

        expect(entity.result, const GameResult.draw());
      });

      test('should convert unknown result to ongoing', () {
        final model = GameHistoryModel(
          id: '000',
          boardSize: 3,
          moves: const [],
          resultType: 'unknown',
          winnerId: null,
          startedAt: DateTime(2025, 11, 17),
          endedAt: DateTime(2025, 11, 17),
        );

        final entity = model.toEntity();

        expect(entity.result, const GameResult.ongoing());
      });

      test('should convert moves list', () {
        final model = GameHistoryModel(
          id: '999',
          boardSize: 3,
          moves: [
            MoveModel(
              playerId: 'x',
              row: 2,
              col: 1,
              timestamp: DateTime(2025, 11, 17, 10, 0, 1),
            ),
            MoveModel(
              playerId: 'o',
              row: 0,
              col: 2,
              timestamp: DateTime(2025, 11, 17, 10, 0, 2),
            ),
          ],
          resultType: 'draw',
          winnerId: null,
          startedAt: DateTime(2025, 11, 17),
          endedAt: DateTime(2025, 11, 17),
        );

        final entity = model.toEntity();

        expect(entity.moves.length, 2);
        expect(entity.moves[0].player, Player.x);
        expect(entity.moves[0].row, 2);
        expect(entity.moves[0].col, 1);
        expect(entity.moves[1].player, Player.o);
        expect(entity.moves[1].row, 0);
        expect(entity.moves[1].col, 2);
      });
    });

    group('MoveModel', () {
      test('should convert from Move entity', () {
        final move = Move(
          player: Player.x,
          row: 1,
          col: 2,
          timestamp: DateTime(2025, 11, 17, 10, 30),
        );

        final model = MoveModel.fromEntity(move);

        expect(model.playerId, 'x');
        expect(model.row, 1);
        expect(model.col, 2);
        expect(model.timestamp, DateTime(2025, 11, 17, 10, 30));
      });

      test('should convert to Move entity with Player X', () {
        final model = MoveModel(
          playerId: 'x',
          row: 0,
          col: 0,
          timestamp: DateTime(2025, 11, 17),
        );

        final entity = model.toEntity();

        expect(entity.player, Player.x);
        expect(entity.row, 0);
        expect(entity.col, 0);
      });

      test('should convert to Move entity with Player O', () {
        final model = MoveModel(
          playerId: 'o',
          row: 2,
          col: 2,
          timestamp: DateTime(2025, 11, 17),
        );

        final entity = model.toEntity();

        expect(entity.player, Player.o);
      });
    });

    group('round-trip conversion', () {
      test('should preserve data through entity -> model -> entity', () {
        final originalEntry = GameHistoryEntry(
          id: 'round-trip-test',
          boardSize: 6,
          moves: [
            Move(
              player: Player.x,
              row: 0,
              col: 0,
              timestamp: DateTime(2025, 11, 17, 10, 0),
            ),
            Move(
              player: Player.o,
              row: 1,
              col: 1,
              timestamp: DateTime(2025, 11, 17, 10, 1),
            ),
            Move(
              player: Player.x,
              row: 2,
              col: 2,
              timestamp: DateTime(2025, 11, 17, 10, 2),
            ),
          ],
          result: GameResult.win(Player.x, [(0, 0), (1, 1), (2, 2)]),
          startedAt: DateTime(2025, 11, 17, 10, 0),
          endedAt: DateTime(2025, 11, 17, 10, 5),
        );

        final model = GameHistoryModel.fromEntity(originalEntry);
        final recoveredEntry = model.toEntity();

        expect(recoveredEntry.id, originalEntry.id);
        expect(recoveredEntry.boardSize, originalEntry.boardSize);
        expect(recoveredEntry.moves.length, originalEntry.moves.length);
        expect(recoveredEntry.result, originalEntry.result);
        expect(recoveredEntry.startedAt, originalEntry.startedAt);
        expect(recoveredEntry.endedAt, originalEntry.endedAt);
      });
    });
  });
}
