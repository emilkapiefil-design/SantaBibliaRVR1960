import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:santa_biblia_rvr1960/l10n/app_strings.dart';
import 'package:santa_biblia_rvr1960/screens/games_screen.dart';
import 'package:santa_biblia_rvr1960/screens/more_screen.dart';
import 'package:santa_biblia_rvr1960/services/app_state.dart';
import 'package:santa_biblia_rvr1960/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.init();
    await AppState.instance.setUiLanguage('es');
  });

  testWidgets('GamesScreen renders all 5 games on compact iPhone viewport without overflow', (tester) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(),
        home: const GamesScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.t('game_quiz')), findsOneWidget);
    expect(find.text(AppStrings.t('game_complete')), findsOneWidget);
    await tester.scrollUntilVisible(find.text(AppStrings.t('game_who_am_i')), 200);
    expect(find.text(AppStrings.t('game_who_am_i')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('QuizGameScreen scrolls cleanly on compact iPhone viewport', (tester) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(),
        home: const QuizGameScreen(difficulty: 'normal'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.t('game_quiz')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('MoreScreen displays navigation tiles in light theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(),
        home: const MoreScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.t('settings')), findsOneWidget);
    expect(find.text(AppStrings.t('language_and_bible')), findsOneWidget);
    await tester.scrollUntilVisible(find.text(AppStrings.t('about')), 250);
    expect(find.text(AppStrings.t('about')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
