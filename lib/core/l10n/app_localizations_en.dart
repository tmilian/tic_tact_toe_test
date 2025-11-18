// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tic Tac Toe';

  @override
  String get newGame => 'New Game';

  @override
  String get history => 'History';

  @override
  String get settings => 'Settings';

  @override
  String get player => 'Player';

  @override
  String get playerX => 'Player X';

  @override
  String get playerO => 'Player O';

  @override
  String playerTurn(String player) {
    return '$player\'s turn';
  }

  @override
  String playerWins(String player) {
    return '$player wins!';
  }

  @override
  String get draw => 'It\'s a draw!';

  @override
  String get gridSize => 'Grid Size';

  @override
  String gridSizeOption(int size) {
    return '${size}x$size';
  }

  @override
  String get playAgain => 'Play Again';

  @override
  String get backToMenu => 'Back to Menu';

  @override
  String get gameHistory => 'Game History';

  @override
  String get noGamesYet => 'No games played yet';

  @override
  String get winner => 'Winner';

  @override
  String get moves => 'Moves';

  @override
  String get duration => 'Duration';

  @override
  String get date => 'Date';

  @override
  String get clearHistory => 'Clear History';

  @override
  String get confirmClearHistory =>
      'Are you sure you want to clear all game history?';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get systemMode => 'System Mode';

  @override
  String get ongoing => 'Ongoing';

  @override
  String get errorLoadingHistory => 'Failed to load game history';

  @override
  String get errorClearingHistory => 'Failed to clear history';

  @override
  String get retry => 'Retry';

  @override
  String get theme => 'Theme';
}
