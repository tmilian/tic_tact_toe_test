import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tact_toe/features/game/data/datasources/local_game_datasource.dart';
import 'package:tic_tact_toe/features/game/data/models/game_history_model.dart';
import 'package:tic_tact_toe/features/game/data/repositories/game_repository_impl.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_history_entry.dart';
import 'package:tic_tact_toe/features/game/domain/entities/game_result.dart';
import 'package:tic_tact_toe/features/game/domain/entities/move.dart';
import 'package:tic_tact_toe/features/game/domain/entities/player.dart';

/// Fake datasource for testing without Hive
class FakeLocalGameDatasource implements LocalGameDatasource {
  final Map<String, GameHistoryModel> _storage = {};

  @override
  Future<void> saveGame(GameHistoryModel model) async {
    _storage[model.id] = model;
  }

  @override
  Future<List<GameHistoryModel>> getAllGames() async {
    return _storage.values.toList();
  }

  @override
  Future<void> clearAll() async {
    _storage.clear();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late GameRepositoryImpl repository;
  late FakeLocalGameDatasource fakeDatasource;

  setUp(() {
    fakeDatasource = FakeLocalGameDatasource();
    repository = GameRepositoryImpl(fakeDatasource);
  });

  group('GameRepositoryImpl', () {
    group('saveGame', () {
      test('should save game entry', () async {
        final entry = GameHistoryEntry(
          id: '1',
          boardSize: 3,
          moves: const [],
          result: GameResult.win(Player.x, [(0, 0), (0, 1), (0, 2)]),
          startedAt: DateTime(2025, 11, 17, 10, 0),
          endedAt: DateTime(2025, 11, 17, 10, 5),
        );

        await repository.saveGame(entry);

        final stored = await fakeDatasource.getAllGames();
        expect(stored.length, 1);
        expect(stored.first.id, '1');
      });

      test('should save multiple game entries', () async {
        final entry1 = GameHistoryEntry(
          id: '1',
          boardSize: 3,
          moves: const [],
          result: GameResult.win(Player.x, [(0, 0), (0, 1), (0, 2)]),
          startedAt: DateTime(2025, 11, 17, 10, 0),
          endedAt: DateTime(2025, 11, 17, 10, 5),
        );

        final entry2 = GameHistoryEntry(
          id: '2',
          boardSize: 6,
          moves: const [],
          result: const GameResult.draw(),
          startedAt: DateTime(2025, 11, 17, 11, 0),
          endedAt: DateTime(2025, 11, 17, 11, 10),
        );

        await repository.saveGame(entry1);
        await repository.saveGame(entry2);

        final stored = await fakeDatasource.getAllGames();
        expect(stored.length, 2);
      });

      test('should convert entity to model correctly', () async {
        final entry = GameHistoryEntry(
          id: 'test-id',
          boardSize: 9,
          moves: [
            Move(
              player: Player.x,
              row: 0,
              col: 0,
              timestamp: DateTime(2025, 11, 17),
            ),
          ],
          result: GameResult.win(Player.o, [(1, 0), (1, 1), (1, 2)]),
          startedAt: DateTime(2025, 11, 17, 10, 0),
          endedAt: DateTime(2025, 11, 17, 10, 30),
        );

        await repository.saveGame(entry);

        final stored = await fakeDatasource.getAllGames();
        expect(stored.first.boardSize, 9);
        expect(stored.first.resultType, 'win');
        expect(stored.first.winnerId, 'o');
        expect(stored.first.moves.length, 1);
      });
    });

    group('getGameHistory', () {
      test('should return empty list when no games', () async {
        final history = await repository.getGameHistory();
        expect(history, isEmpty);
      });

      test('should return all saved games', () async {
        final entry1 = GameHistoryEntry(
          id: '1',
          boardSize: 3,
          moves: const [],
          result: GameResult.win(Player.x, [(0, 0), (0, 1), (0, 2)]),
          startedAt: DateTime(2025, 11, 17, 10, 0),
          endedAt: DateTime(2025, 11, 17, 10, 5),
        );

        final entry2 = GameHistoryEntry(
          id: '2',
          boardSize: 3,
          moves: const [],
          result: const GameResult.draw(),
          startedAt: DateTime(2025, 11, 17, 11, 0),
          endedAt: DateTime(2025, 11, 17, 11, 10),
        );

        await repository.saveGame(entry1);
        await repository.saveGame(entry2);

        final history = await repository.getGameHistory();
        expect(history.length, 2);
      });

      test('should sort by endedAt descending (most recent first)', () async {
        final olderEntry = GameHistoryEntry(
          id: '1',
          boardSize: 3,
          moves: const [],
          result: GameResult.win(Player.x, [(0, 0), (0, 1), (0, 2)]),
          startedAt: DateTime(2025, 11, 17, 10, 0),
          endedAt: DateTime(2025, 11, 17, 10, 5),
        );

        final newerEntry = GameHistoryEntry(
          id: '2',
          boardSize: 3,
          moves: const [],
          result: const GameResult.draw(),
          startedAt: DateTime(2025, 11, 17, 11, 0),
          endedAt: DateTime(2025, 11, 17, 11, 10),
        );

        // Save older first
        await repository.saveGame(olderEntry);
        await repository.saveGame(newerEntry);

        final history = await repository.getGameHistory();

        // Newer should be first
        expect(history.first.id, '2');
        expect(history.last.id, '1');
      });

      test('should convert models to entities correctly', () async {
        final entry = GameHistoryEntry(
          id: 'conversion-test',
          boardSize: 6,
          moves: [
            Move(
              player: Player.o,
              row: 1,
              col: 2,
              timestamp: DateTime(2025, 11, 17),
            ),
          ],
          result: GameResult.win(Player.o, [(1, 0), (1, 1), (1, 2)]),
          startedAt: DateTime(2025, 11, 17, 10, 0),
          endedAt: DateTime(2025, 11, 17, 10, 15),
        );

        await repository.saveGame(entry);
        final history = await repository.getGameHistory();

        expect(history.first.id, 'conversion-test');
        expect(history.first.boardSize, 6);
        expect(history.first.moves.length, 1);
        expect(history.first.moves.first.player, Player.o);
        expect(history.first.result, isA<GameResultWin>());
      });
    });

    group('clearHistory', () {
      test('should clear all games', () async {
        final entry = GameHistoryEntry(
          id: '1',
          boardSize: 3,
          moves: const [],
          result: GameResult.win(Player.x, [(0, 0), (0, 1), (0, 2)]),
          startedAt: DateTime(2025, 11, 17),
          endedAt: DateTime(2025, 11, 17),
        );

        await repository.saveGame(entry);
        expect((await repository.getGameHistory()).length, 1);

        await repository.clearHistory();
        expect((await repository.getGameHistory()).length, 0);
      });

      test('should work on empty history', () async {
        await repository.clearHistory();
        final history = await repository.getGameHistory();
        expect(history, isEmpty);
      });

      test('should clear multiple games', () async {
        for (int i = 0; i < 5; i++) {
          await repository.saveGame(
            GameHistoryEntry(
              id: 'game-$i',
              boardSize: 3,
              moves: const [],
              result: const GameResult.draw(),
              startedAt: DateTime(2025, 11, 17),
              endedAt: DateTime(2025, 11, 17),
            ),
          );
        }

        expect((await repository.getGameHistory()).length, 5);

        await repository.clearHistory();
        expect((await repository.getGameHistory()).length, 0);
      });
    });
  });
}
