import '../../domain/entities/game_history_entry.dart';
import '../../domain/repositories/game_repository.dart';
import '../datasources/local_game_datasource.dart';
import '../models/game_history_model.dart';

class GameRepositoryImpl implements GameRepository {
  final LocalGameDatasource _datasource;

  GameRepositoryImpl(this._datasource);

  @override
  Future<void> saveGame(GameHistoryEntry entry) async {
    final model = GameHistoryModel.fromEntity(entry);
    await _datasource.saveGame(model);
  }

  @override
  Future<List<GameHistoryEntry>> getGameHistory() async {
    final models = await _datasource.getAllGames();
    return models.map((m) => m.toEntity()).toList()
      ..sort((a, b) => b.endedAt.compareTo(a.endedAt));
  }

  @override
  Future<void> clearHistory() async {
    await _datasource.clearAll();
  }
}
