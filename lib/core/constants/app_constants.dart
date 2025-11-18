/// Application constants
abstract final class AppConstants {
  /// Available grid sizes for the game
  static const List<int> gridSizes = [3, 6, 9];

  /// Default grid size
  static const int defaultGridSize = 3;

  /// Hive box names
  static const String gameHistoryBox = 'game_history';
  static const String settingsBox = 'settings';

  /// Settings keys
  static const String themeModeKey = 'theme_mode';
  static const String gridSizeKey = 'grid_size';

  /// UI Constants
  /// Cell padding for game symbols
  static const double cellSymbolPadding = 24.0;

  /// Font size for game symbols
  static const double symbolFontSize = 48.0;

  /// Animation durations (in milliseconds)
  static const int cellAnimationDuration = 200;
  static const int winLineAnimationDuration = 300;
  static const int winLineScaleDuration = 400;
  static const int listItemAnimationDelay = 50;

  /// Error icon size
  static const double errorIconSize = 64.0;

  /// Winning line stroke width
  static const double winningLineWidth = 6.0;
  static const double winningLineGlowWidth = 16.0;
  static const double winningLineBlurRadius = 8.0;
}
