import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:santa_biblia_rvr1960/l10n/app_strings.dart';
import 'package:santa_biblia_rvr1960/l10n/game_bank.dart';
import 'package:santa_biblia_rvr1960/models/bible_models.dart';
import 'package:santa_biblia_rvr1960/services/app_state.dart';
import 'package:santa_biblia_rvr1960/services/bible_service.dart';
import 'package:santa_biblia_rvr1960/services/bible_versions_service.dart';
import 'package:santa_biblia_rvr1960/services/notification_service.dart';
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
    expect(SearchService.normalize('coração, bênção, pão'), 'coracao, bencao, pao');
    expect(SearchService.normalize('être français, Ésaïe, cœur, æon'), 'etre francais, esaie, coeur, aeon');
  });

  test('BibleService localizes French APEE book names', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.init();
    await AppState.instance.setBibleVersion('fr_apee');

    final books = await BibleService.instance.loadBooks();
    expect(books.length, 66);
    expect(books.firstWhere((b) => b.folder == 'genesis').name, 'Genèse');
    expect(books.firstWhere((b) => b.folder == 'salmos').name, 'Psaumes');
    expect(books.firstWhere((b) => b.folder == 'mateo').name, 'Matthieu');
    expect(books.firstWhere((b) => b.folder == 'apocalipsis').name, 'Apocalypse');

    await AppState.instance.setBibleVersion('rvr1960');
  });

  test('AppState supports favorites, notes, history, plans, and batched resets', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.init();

    const fav = FavoriteVerse(
      bookFolder: 'juan',
      bookName: 'Juan',
      chapter: 3,
      verse: 16,
      text: 'Porque de tal manera amó Dios al mundo...',
      savedAt: '2026-12-20T00:00:00Z',
      collection: 'Promesas',
    );
    await AppState.instance.saveFavorite(fav);
    expect(AppState.instance.isFavorite('juan', 3, 16), true);
    await AppState.instance.removeFavorite(fav.key);
    expect(AppState.instance.isFavorite('juan', 3, 16), false);

    const note = NoteItem(
      id: 'n1',
      title: 'Reflexión',
      content: 'Versículo clave',
      bookFolder: 'salmos',
      bookName: 'Salmos',
      chapter: 23,
      verse: 1,
      createdAt: '2026-12-20T00:00:00Z',
      updatedAt: '2026-12-20T00:00:00Z',
    );
    await AppState.instance.saveNote(note);
    expect(AppState.instance.notes.length, 1);
    await AppState.instance.deleteNote('n1');
    expect(AppState.instance.notes, isEmpty);

    await AppState.instance.addHistory(const HistoryEntry(
      bookFolder: 'genesis',
      bookName: 'Génesis',
      chapter: 1,
      verse: 1,
      text: 'En el principio...',
      visitedAt: '2026-12-20T00:00:00Z',
    ));
    await AppState.instance.addHistory(const HistoryEntry(
      bookFolder: 'genesis',
      bookName: 'Génesis',
      chapter: 1,
      verse: 1,
      text: 'En el principio...',
      visitedAt: '2026-12-20T01:00:00Z',
    ));
    expect(AppState.instance.history.length, 1);
    await AppState.instance.clearHistory();
    expect(AppState.instance.history, isEmpty);

    await AppState.instance.setPlanDone('gospels30|mateo|1', true);
    expect(AppState.instance.planDone['gospels30|mateo|1'], true);

    await AppState.instance.setThemeMode('dark');
    expect(AppState.instance.darkMode, true);
    expect(AppState.instance.readerTexture, 'dark');
    await AppState.instance.resetThemeDefaults();
    expect(AppState.instance.themeMode, 'light');
    expect(AppState.instance.readerTexture, 'parchment');
    expect(AppState.instance.palette, 'azul_dorado');

    await AppState.instance.setTtsVoice('es-voice', 'es-ES');
    await AppState.instance.setTtsVoice('other-voice', null);
    expect(AppState.instance.ttsVoiceLocale, isNull);
    await AppState.instance.resetAudioDefaults();
    expect(AppState.instance.ttsVoiceName, isNull);
    expect(AppState.instance.ttsRate, 0.45);
  });

  test('BibleVersionsService reports accurate offline sizes for all 4 translations', () {
    for (final v in BibleVersionsService.catalog) {
      expect(v.isInstalled, true);
      expect(v.sizeKb, greaterThan(3000));
    }
  });

  test('NotificationService computes slots and deterministic verse hashes', () {
    expect(NotificationService.currentSlotFor(DateTime(2026, 12, 20, 8)), 0);
    expect(NotificationService.currentSlotFor(DateTime(2026, 12, 20, 14)), 1);
    expect(NotificationService.currentSlotFor(DateTime(2026, 12, 20, 20)), 2);
    expect(NotificationService.slotHour(0), 8);
    expect(NotificationService.slotHour(1), 13);
    expect(NotificationService.slotHour(2), 19);

    final h1 = NotificationService.verseHashFor(DateTime(2026, 12, 20), 0, 123456);
    final h2 = NotificationService.verseHashFor(DateTime(2026, 12, 20), 0, 123456);
    final h3 = NotificationService.verseHashFor(DateTime(2026, 12, 20), 1, 123456);
    expect(h1, equals(h2));
    expect(h1, greaterThanOrEqualTo(0));
    expect(h1, isNot(equals(h3)));
  });

  test('SearchService handles Portuguese and French reference lookups', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.instance.init();

    await AppState.instance.setBibleVersion('pt_aa');
    final ptRes = await SearchService.instance.search('Salmos 23:1');
    expect(ptRes.length, 1);
    expect(ptRes.first.book.folder, 'salmos');

    await AppState.instance.setBibleVersion('fr_apee');
    final frRes = await SearchService.instance.search('Psaumes 23:1');
    expect(frRes.length, 1);
    expect(frRes.first.book.name, 'Psaumes');

    await AppState.instance.setBibleVersion('rvr1960');
  });
}
