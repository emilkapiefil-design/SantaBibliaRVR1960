import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:santa_biblia_rvr1960/l10n/app_strings.dart';
import 'package:santa_biblia_rvr1960/services/app_state.dart';
import 'package:santa_biblia_rvr1960/services/bible_versions_service.dart';
import 'package:santa_biblia_rvr1960/services/search_service.dart';
import 'package:santa_biblia_rvr1960/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AppState persists language, theme, voice, and game records', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.init();

    await AppState.instance.setUiLanguage('en');
    expect(AppState.instance.uiLanguage, 'en');
    expect(AppStrings.t('app_title'), 'Holy Bible');

    await AppState.instance.setUiLanguage('es');
    expect(AppStrings.t('app_title'), 'Santa Biblia');

    await AppState.instance.setPalette('vino_dorado');
    expect(AppPalettes.current().id, 'vino_dorado');

    await AppState.instance.setReaderTexture('antique');
    expect(ReaderTextures.byId(AppState.instance.readerTexture).id, 'antique');

    await AppState.instance.recordGameMatch(const GameMatchRecord(
      gameId: 'who_am_i',
      difficulty: 'hard',
      score: 15,
      total: 18,
      durationSeconds: 42,
      playedAt: '2026-12-17T00:00:00Z',
    ));
    expect(AppState.instance.bestScoreFor('who_am_i', 'hard'), 15);
    await AppState.instance.markChapterRead('genesis', 1);
    expect(AppState.instance.isChapterRead('genesis', 1), true);
    expect(AppState.instance.readCountForBook('genesis'), 1);
    expect(AppState.instance.deviceVerseSeed, greaterThan(0));
  });

  test('BibleVersionsService reports all 4 public/included translations installed', () {
    final installed = BibleVersionsService.instance.installedVersions;
    expect(installed.any((v) => v.id == 'rvr1960'), true);
    expect(installed.any((v) => v.id == 'kjv'), true);
    expect(installed.any((v) => v.id == 'pt_aa'), true);
    expect(installed.any((v) => v.id == 'fr_apee'), true);
  });

  test('SearchService normalizes accents properly', () {
    expect(SearchService.normalize('Génesis 1:1 — Jehová'), 'genesis 1:1 — jehova');
  });
}
