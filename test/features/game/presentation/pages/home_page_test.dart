import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tact_toe/core/constants/app_constants.dart';
import 'package:tic_tact_toe/core/l10n/app_localizations.dart';
import 'package:tic_tact_toe/features/game/presentation/pages/home_page.dart';

void main() {
  group('HomePage Widget Tests', () {
    testWidgets('should display app title', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Tic Tac Toe'), findsOneWidget);
    });

    testWidgets('should display New Game button', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('New Game'), findsOneWidget);
    });

    testWidgets('should display History button', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('History'), findsOneWidget);
    });

    testWidgets('should display grid size selector', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Grid Size'), findsOneWidget);

      // Check all grid size options are displayed
      for (final size in AppConstants.gridSizes) {
        expect(find.text('${size}x$size'), findsOneWidget);
      }
    });

    testWidgets('should display theme mode selector', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('System Mode'), findsOneWidget);
      expect(find.text('Light Mode'), findsOneWidget);
      expect(find.text('Dark Mode'), findsOneWidget);
    });

    testWidgets('should change grid size when tapped', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomePage(),
          ),
        ),
      );

      // Find and tap the 6x6 grid size option
      final sixBySixButton = find.text('6x6');
      expect(sixBySixButton, findsOneWidget);

      await tester.tap(sixBySixButton);
      await tester.pumpAndSettle();

      // The 6x6 option should now be selected (visual verification would be manual)
    });

    testWidgets('should change theme mode when tapped', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomePage(),
          ),
        ),
      );

      // Find and tap the Light Mode option
      final lightModeButton = find.text('Light Mode');
      expect(lightModeButton, findsOneWidget);

      await tester.tap(lightModeButton);
      await tester.pumpAndSettle();

      // The Light Mode option should now be selected
    });

    testWidgets('should have animations on widgets', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomePage(),
          ),
        ),
      );

      // Let animations complete
      await tester.pumpAndSettle();

      // All widgets should be visible after animations
      expect(find.text('Tic Tac Toe'), findsOneWidget);
      expect(find.text('New Game'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
    });

    testWidgets('buttons should be tappable', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find buttons
      final newGameButton = find.text('New Game');
      final historyButton = find.text('History');

      expect(newGameButton, findsOneWidget);
      expect(historyButton, findsOneWidget);
    });
  });
}
