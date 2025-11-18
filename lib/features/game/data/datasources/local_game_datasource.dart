import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/game_history_model.dart';

/// Local data source for game persistence using Hive
/// This class manages a Hive box for storing game history.
class LocalGameDatasource {
  Box<GameHistoryModel>? _box;

  /// Gets the Hive box, opening it if necessary
  Future<Box<GameHistoryModel>> get box async {
    _box ??= await Hive.openBox<GameHistoryModel>(AppConstants.gameHistoryBox);
    return _box!;
  }

  /// Saves a game history entry
  Future<void> saveGame(GameHistoryModel model) async {
    try {
      final b = await box;
      await b.put(model.id, model);
    } catch (error, stackTrace) {
      debugPrint('Error saving game to Hive: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Retrieves all game history entries
  Future<List<GameHistoryModel>> getAllGames() async {
    try {
      final b = await box;
      return b.values.toList();
    } catch (error, stackTrace) {
      debugPrint('Error retrieving games from Hive: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Clears all game history
  Future<void> clearAll() async {
    try {
      final b = await box;
      await b.clear();
    } catch (error, stackTrace) {
      debugPrint('Error clearing games from Hive: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Closes the Hive box and releases resources
  Future<void> dispose() async {
    await _box?.close();
    _box = null;
  }
}
