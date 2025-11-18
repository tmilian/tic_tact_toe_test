import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../data/datasources/local_game_datasource.dart';
import '../../data/repositories/game_repository_impl.dart';
import '../../domain/entities/game_history_entry.dart';
import '../../domain/entities/game_state.dart';
import '../../domain/repositories/game_repository.dart';
import '../../domain/usecases/check_winner.dart';
import '../../domain/usecases/make_move.dart';

part 'game_providers.g.dart';

/// Provider for the local game datasource
///
/// This is a singleton provider that keeps the datasource alive
/// for the lifetime of the app to avoid repeatedly opening/closing
/// the Hive box. The box is properly disposed when the provider is disposed.
@Riverpod(keepAlive: true)
LocalGameDatasource localGameDatasource(Ref ref) {
  final datasource = LocalGameDatasource();
  ref.onDispose(() async {
    await datasource.dispose();
  });
  return datasource;
}

/// Provider for the game repository
@riverpod
GameRepository gameRepository(Ref ref) {
  return GameRepositoryImpl(ref.watch(localGameDatasourceProvider));
}

/// Provider for the check winner use case
@riverpod
CheckWinner checkWinner(Ref ref) {
  return CheckWinner();
}

/// Provider for the make move use case
@riverpod
MakeMove makeMove(Ref ref) {
  return MakeMove(ref.watch(checkWinnerProvider));
}

/// Provider for the current grid size setting
@riverpod
class GridSize extends _$GridSize {
  @override
  int build() => AppConstants.defaultGridSize;

  void setSize(int size) {
    if (AppConstants.gridSizes.contains(size)) {
      state = size;
    }
  }
}

/// Provider for the current theme mode
@riverpod
class AppThemeMode extends _$AppThemeMode {
  @override
  ThemeMode build() => ThemeMode.system;

  void setMode(ThemeMode mode) {
    state = mode;
  }
}

/// Provider for the current game state
@riverpod
class CurrentGame extends _$CurrentGame {
  @override
  GameState build() {
    final gridSize = ref.watch(gridSizeProvider);
    return GameState.newGame(gridSize);
  }

  void makeMove(int row, int col) {
    final makeMoveUseCase = ref.read(makeMoveProvider);
    final newState = makeMoveUseCase(state, row, col);
    if (newState != null) {
      state = newState;

      // Save game if finished
      if (!newState.isOngoing) {
        _saveGame(newState);
      }
    }
  }

  void resetGame() {
    final gridSize = ref.read(gridSizeProvider);
    state = GameState.newGame(gridSize);
  }

  Future<void> _saveGame(GameState gameState) async {
    try {
      const uuid = Uuid();
      final entry = GameHistoryEntry(
        id: uuid.v4(), // Generate a proper UUID instead of timestamp
        boardSize: gameState.board.size,
        moves: gameState.moves,
        result: gameState.result,
        startedAt: gameState.startedAt,
        endedAt: gameState.endedAt ?? DateTime.now(),
      );

      await ref.read(gameRepositoryProvider).saveGame(entry);
      ref.invalidate(gameHistoryProvider);
    } catch (error, stackTrace) {
      debugPrint('Error saving game: $error');
      debugPrintStack(stackTrace: stackTrace);
      // Note: We don't rethrow here to avoid disrupting the game flow
      // The game continues even if history save fails
    }
  }
}

/// Provider for game history
@riverpod
Future<List<GameHistoryEntry>> gameHistory(Ref ref) async {
  return ref.watch(gameRepositoryProvider).getGameHistory();
}

/// Provider to clear game history
@Riverpod(keepAlive: true)
class ClearHistory extends _$ClearHistory {
  @override
  FutureOr<void> build() {}

  Future<void> clear() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(gameRepositoryProvider).clearHistory();
      ref.invalidate(gameHistoryProvider);
    });
  }
}
