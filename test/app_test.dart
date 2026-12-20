import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:santa_biblia_rvr1960/l10n/app_strings.dart';
import 'package:santa_biblia_rvr1960/l10n/game_bank.dart';
import 'package:santa_biblia_rvr1960/models/bible_models.dart';
import 'package:santa_biblia_rvr1960/services/app_state.dart';
import 'package:santa_biblia_rvr1960/services/bible_service.dart';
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

  test('BibleService loads Genesis 1, Psalm 23, John 3, and Revelation 22 across all 4 translations', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.init();

    for (final ver in ['rvr1960', 'kjv', 'pt_aa', 'fr_apee']) {
      await AppState.instance.setBibleVersion(ver);
      final books = await BibleService.instance.loadBooks();
      expect(books.length, 66);

      final gen1 = await BibleService.instance.loadChapter('genesis', 1);
      final psa23 = await BibleService.instance.loadChapter('salmos', 23);
      final john3 = await BibleService.instance.loadChapter('juan', 3);
      final rev22 = await BibleService.instance.loadChapter('apocalipsis', 22);

      expect(gen1.verses, isNotEmpty);
      expect(psa23.verses, isNotEmpty);
      expect(john3.verses, isNotEmpty);
      expect(rev22.verses, isNotEmpty);
    }

    await AppState.instance.setBibleVersion('rvr1960');
  });

  test('SearchService resolves biblical references offline', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.init();

    await AppState.instance.setBibleVersion('rvr1960');
    final esRes = await SearchService.instance.search('Juan 3:16');
    expect(esRes.length, 1);
    expect(esRes.first.book.folder, 'juan');
    expect(esRes.first.chapter, 3);
    expect(esRes.first.verse, 16);

    await AppState.instance.setBibleVersion('kjv');
    final enRes = await SearchService.instance.search('John 3:16');
    expect(enRes.length, 1);
    expect(enRes.first.text.toLowerCase(), contains('god so loved the world'));

    await AppState.instance.setBibleVersion('rvr1960');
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
