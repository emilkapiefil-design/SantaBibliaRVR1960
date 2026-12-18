import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:santa_biblia_rvr1960/l10n/app_strings.dart';
import 'package:santa_biblia_rvr1960/l10n/game_bank.dart';
import 'package:santa_biblia_rvr1960/models/bible_models.dart';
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
    expect(AppState.instance.gameHistory.length, 1);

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
    expect(BibleVersionsService.instance.byId('kjv').shortCode, 'KJV');
    expect(BibleVersionsService.instance.byId('pt_aa').shortCode, 'AA');
    expect(BibleVersionsService.instance.byId('fr_apee').shortCode, 'APEE');
  });

  test('GameBank returns localized questions for all 4 languages', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.init();
    for (final lang in ['es', 'en', 'pt', 'fr']) {
      await AppState.instance.setUiLanguage(lang);
      expect(GameBank.quizQuestions().length, 13);
      expect(GameBank.trueFalseItems().length, 8);
      expect(GameBank.whoAmICharacters().length, 6);
    }
  });

  test('decodeList safely handles corrupted JSON without throwing', () {
    expect(decodeList('{bad_json', FavoriteVerse.fromJson), isEmpty);
    expect(decodeList('', FavoriteVerse.fromJson), isEmpty);
    expect(decodeList(null, FavoriteVerse.fromJson), isEmpty);
  });

  test('SearchService normalizes accents properly', () {
    expect(SearchService.normalize('Génesis 1:1 — Jehová'), 'genesis 1:1 — jehova');
  });
}
