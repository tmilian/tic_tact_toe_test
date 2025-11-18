import '../entities/game_history_entry.dart';

/// Abstract repository for game persistence
abstract interface class GameRepository {
  /// Saves a completed game to history
  Future<void> saveGame(GameHistoryEntry entry);

  /// Retrieves all game history entries
  Future<List<GameHistoryEntry>> getGameHistory();

  /// Clears all game history
  Future<void> clearHistory();
}
