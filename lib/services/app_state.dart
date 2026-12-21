import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bible_models.dart';

class GameMatchRecord {
  final String gameId;
  final String difficulty;
  final int score;
  final int total;
  final int durationSeconds;
  final String playedAt;

  const GameMatchRecord({
    required this.gameId,
    required this.difficulty,
    required this.score,
    required this.total,
    required this.durationSeconds,
    required this.playedAt,
  });

  Map<String, dynamic> toJson() => {
        'gameId': gameId,
        'difficulty': difficulty,
        'score': score,
        'total': total,
        'durationSeconds': durationSeconds,
        'playedAt': playedAt,
      };

  factory GameMatchRecord.fromJson(Map<String, dynamic> j) => GameMatchRecord(
        gameId: j['gameId'] ?? 'quiz',
        difficulty: j['difficulty'] ?? 'normal',
        score: (j['score'] as num?)?.toInt() ?? 0,
        total: (j['total'] as num?)?.toInt() ?? 0,
        durationSeconds: (j['durationSeconds'] as num?)?.toInt() ?? 0,
        playedAt: j['playedAt'] ?? '',
      );
}

class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();
  static final ValueNotifier<int> instanceNotifier = ValueNotifier<int>(0);

  static const _kProgress = 'reading_progress';
  static const _kFavorites = 'favorites';
  static const _kNotes = 'notes';
  static const _kHistory = 'history';
  static const _kDark = 'dark_mode';
  static const _kThemeMode = 'theme_mode';
  static const _kFontSize = 'font_size';
  static const _kFontFamily = 'font_family';
  static const _kLineHeight = 'line_height';
  static const _kVerseSpacing = 'verse_spacing';
  static const _kSideMargin = 'side_margin';
  static const _kParagraphSpacing = 'paragraph_spacing';
  static const _kReaderTexture = 'reader_texture';
  static const _kPalette = 'palette';
  static const _kShowVerseNumbers = 'show_verse_numbers';
  static const _kVerseNumStyle = 'verse_num_style';
  static const _kAutoScroll = 'auto_scroll';
  static const _kCustomColors = 'custom_colors';
  static const _kPlan = 'plan_progress';

  static const _kUiLanguage = 'ui_language';
  static const _kBibleVersion = 'bible_version';

  static const _kTtsEngine = 'tts_engine';
  static const _kTtsLanguage = 'tts_language';
  static const _kTtsVoiceName = 'tts_voice_name';
  static const _kTtsVoiceLocale = 'tts_voice_locale';
  static const _kTtsRate = 'tts_rate';
  static const _kTtsPitch = 'tts_pitch';
  static const _kTtsVolume = 'tts_volume';
  static const _kPauseVerses = 'tts_pause_verses';
  static const _kPauseChapters = 'tts_pause_chapters';
  static const _kContinuousReading = 'tts_continuous';
  static const _kBackgroundAudio = 'tts_background';
  static const _kResumeLastPos = 'tts_resume_last';

  static const _kGameHistory = 'game_history';
  static const _kGameBestScores = 'game_best_scores';

  static const _kNotifMorning = 'notif_morning';
  static const _kNotifAfternoon = 'notif_afternoon';
  static const _kNotifNight = 'notif_night';

  static const _kDeviceVerseSeed = 'device_verse_seed';
  static const _kReadChapters = 'read_chapters';

  late SharedPreferences _prefs;

  ReadingProgress progress = ReadingProgress.fallback;
  List<FavoriteVerse> favorites = [];
  List<NoteItem> notes = [];
  List<HistoryEntry> history = [];
  Map<String, bool> planDone = {};

  // Language & translation
  String uiLanguage = 'es';
  String bibleVersion = 'rvr1960';

  // Appearance
  bool darkMode = false;
  String themeMode = 'light'; // light, dark, system
  String palette = 'azul_dorado';
  String readerTexture = 'parchment';
  String fontFamily = 'SerifBible';
  double fontSize = 20.0;
  double lineHeight = 1.55;
  double verseSpacing = 12.0;
  double sideMargin = 18.0;
  double paragraphSpacing = 8.0;
  bool showVerseNumbers = true;
  String verseNumStyle = 'plain'; // plain, superscript, badge
  bool autoScroll = true;
  Map<String, int> customColors = {};

  // Voice & Audio
  String? ttsEngine;
  String? ttsLanguage;
  String? ttsVoiceName;
  String? ttsVoiceLocale;
  double ttsRate = 0.45;
  double ttsPitch = 1.0;
  double ttsVolume = 0.95;
  int pauseBetweenVersesMs = 350;
  int pauseBetweenChaptersMs = 1200;
  bool continuousReading = true;
  bool backgroundAudio = true;
  bool resumeLastPosition = true;

  // Games persistence
  List<GameMatchRecord> gameHistory = [];
  Map<String, int> gameBestScores = {};

  // Daily notifications
  bool notifMorning = true;
  bool notifAfternoon = true;
  bool notifNight = true;

  // Per-device unique seed & reading progress count
  int deviceVerseSeed = 1;
  Map<String, List<int>> readChapters = {};

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs.getString(_kProgress);
    if (p != null) {
      try {
        progress = ReadingProgress.fromJson(jsonDecode(p));
      } catch (_) {}
    }
    favorites = decodeList(_prefs.getString(_kFavorites), FavoriteVerse.fromJson);
    notes = decodeList(_prefs.getString(_kNotes), NoteItem.fromJson);
    history = decodeList(_prefs.getString(_kHistory), HistoryEntry.fromJson);

    uiLanguage = _prefs.getString(_kUiLanguage) ?? 'es';
    bibleVersion = _prefs.getString(_kBibleVersion) ?? 'rvr1960';

    darkMode = _prefs.getBool(_kDark) ?? false;
    themeMode = _prefs.getString(_kThemeMode) ?? (darkMode ? 'dark' : 'light');
    palette = _prefs.getString(_kPalette) ?? 'azul_dorado';
    readerTexture = _prefs.getString(_kReaderTexture) ?? 'parchment';
    fontFamily = _prefs.getString(_kFontFamily) ?? 'SerifBible';
    fontSize = _prefs.getDouble(_kFontSize) ?? 20.0;
    lineHeight = _prefs.getDouble(_kLineHeight) ?? 1.55;
    verseSpacing = _prefs.getDouble(_kVerseSpacing) ?? 12.0;
    sideMargin = _prefs.getDouble(_kSideMargin) ?? 18.0;
    paragraphSpacing = _prefs.getDouble(_kParagraphSpacing) ?? 8.0;
    showVerseNumbers = _prefs.getBool(_kShowVerseNumbers) ?? true;
    verseNumStyle = _prefs.getString(_kVerseNumStyle) ?? 'plain';
    autoScroll = _prefs.getBool(_kAutoScroll) ?? true;

    final ccRaw = _prefs.getString(_kCustomColors);
    if (ccRaw != null) {
      try {
        final m = jsonDecode(ccRaw) as Map<String, dynamic>;
        customColors = m.map((k, v) => MapEntry(k, (v as num).toInt()));
      } catch (_) {}
    }

    ttsEngine = _prefs.getString(_kTtsEngine);
    ttsLanguage = _prefs.getString(_kTtsLanguage);
    ttsVoiceName = _prefs.getString(_kTtsVoiceName);
    ttsVoiceLocale = _prefs.getString(_kTtsVoiceLocale);
    ttsRate = _prefs.getDouble(_kTtsRate) ?? 0.45;
    ttsPitch = _prefs.getDouble(_kTtsPitch) ?? 1.0;
    ttsVolume = _prefs.getDouble(_kTtsVolume) ?? 0.95;
    pauseBetweenVersesMs = _prefs.getInt(_kPauseVerses) ?? 350;
    pauseBetweenChaptersMs = _prefs.getInt(_kPauseChapters) ?? 1200;
    continuousReading = _prefs.getBool(_kContinuousReading) ?? true;
    backgroundAudio = _prefs.getBool(_kBackgroundAudio) ?? true;
    resumeLastPosition = _prefs.getBool(_kResumeLastPos) ?? true;

    final planRaw = _prefs.getString(_kPlan);
    if (planRaw != null) {
      try {
        final m = jsonDecode(planRaw) as Map<String, dynamic>;
        planDone = m.map((k, v) => MapEntry(k, v == true));
      } catch (_) {}
    }

    gameHistory = decodeList(_prefs.getString(_kGameHistory), GameMatchRecord.fromJson);
    final gbRaw = _prefs.getString(_kGameBestScores);
    if (gbRaw != null) {
      try {
        final m = jsonDecode(gbRaw) as Map<String, dynamic>;
        gameBestScores = m.map((k, v) => MapEntry(k, (v as num).toInt()));
      } catch (_) {}
    }

    notifMorning = _prefs.getBool(_kNotifMorning) ?? true;
    notifAfternoon = _prefs.getBool(_kNotifAfternoon) ?? true;
    notifNight = _prefs.getBool(_kNotifNight) ?? true;

    int? seed = _prefs.getInt(_kDeviceVerseSeed);
    if (seed == null || seed <= 0) {
      seed = Random.secure().nextInt(900000) + 100000;
      await _prefs.setInt(_kDeviceVerseSeed, seed);
    }
    deviceVerseSeed = seed;

    final rcRaw = _prefs.getString(_kReadChapters);
    if (rcRaw != null) {
      try {
        final m = jsonDecode(rcRaw) as Map<String, dynamic>;
        readChapters = m.map(
          (k, v) => MapEntry(k, (v as List<dynamic>).map((e) => (e as num).toInt()).toList()),
        );
      } catch (_) {}
    }
  }

  void _notify() {
    notifyListeners();
    instanceNotifier.value++;
  }

  Future<void> saveProgress(ReadingProgress p) async {
    progress = p;
    await _prefs.setString(_kProgress, jsonEncode(p.toJson()));
    await markChapterRead(p.bookFolder, p.chapter, notify: false);
    _notify();
  }

  Future<void> markChapterRead(String bookFolder, int chapter, {bool notify = true}) async {
    final list = readChapters[bookFolder] ?? <int>[];
    if (!list.contains(chapter)) {
      list.add(chapter);
      list.sort();
      readChapters[bookFolder] = list;
      await _prefs.setString(_kReadChapters, jsonEncode(readChapters));
      if (notify) _notify();
    }
  }

  int readCountForBook(String bookFolder) => readChapters[bookFolder]?.length ?? 0;

  bool isChapterRead(String bookFolder, int chapter) =>
      readChapters[bookFolder]?.contains(chapter) ?? false;

  Future<void> addHistory(HistoryEntry e) async {
    history.removeWhere((h) => h.bookFolder == e.bookFolder && h.chapter == e.chapter && h.verse == e.verse);
    history.insert(0, e);
    if (history.length > 150) history = history.sublist(0, 150);
    await _prefs.setString(_kHistory, encodeList(history, (x) => x.toJson()));
    _notify();
  }

  Future<void> clearHistory() async {
    history = [];
    await _prefs.remove(_kHistory);
    _notify();
  }

  bool isFavorite(String folder, int chapter, int verse) {
    return favorites.any((f) => f.bookFolder == folder && f.chapter == chapter && f.verse == verse);
  }

  Future<void> toggleFavorite(FavoriteVerse v) async {
    final idx = favorites.indexWhere((f) => f.key == v.key);
    if (idx >= 0) {
      favorites.removeAt(idx);
    } else {
      favorites.insert(0, v);
    }
    await _prefs.setString(_kFavorites, encodeList(favorites, (x) => x.toJson()));
    _notify();
  }

  Future<void> saveFavorite(FavoriteVerse v) async {
    final idx = favorites.indexWhere((f) => f.key == v.key);
    if (idx >= 0) {
      favorites[idx] = v;
    } else {
      favorites.insert(0, v);
    }
    await _prefs.setString(_kFavorites, encodeList(favorites, (x) => x.toJson()));
    _notify();
  }

  Future<void> setNotifMorning(bool v) async {
    notifMorning = v;
    await _prefs.setBool(_kNotifMorning, v);
    _notify();
  }

  Future<void> setNotifAfternoon(bool v) async {
    notifAfternoon = v;
    await _prefs.setBool(_kNotifAfternoon, v);
    _notify();
  }

  Future<void> setNotifNight(bool v) async {
    notifNight = v;
    await _prefs.setBool(_kNotifNight, v);
    _notify();
  }

  Future<void> removeFavorite(String key) async {
    favorites.removeWhere((f) => f.key == key);
    await _prefs.setString(_kFavorites, encodeList(favorites, (x) => x.toJson()));
    _notify();
  }

  Future<void> saveNote(NoteItem n) async {
    final idx = notes.indexWhere((x) => x.id == n.id);
    if (idx >= 0) {
      notes[idx] = n;
    } else {
      notes.insert(0, n);
    }
    await _prefs.setString(_kNotes, encodeList(notes, (x) => x.toJson()));
    _notify();
  }

  Future<void> deleteNote(String id) async {
    notes.removeWhere((n) => n.id == id);
    await _prefs.setString(_kNotes, encodeList(notes, (x) => x.toJson()));
    _notify();
  }

  Future<void> setUiLanguage(String v) async {
    uiLanguage = v;
    await _prefs.setString(_kUiLanguage, v);
    _notify();
  }

  Future<void> setBibleVersion(String v) async {
    bibleVersion = v;
    await _prefs.setString(_kBibleVersion, v);
    _notify();
  }

  Future<void> setThemeMode(String v) async {
    themeMode = v;
    darkMode = v == 'dark';
    if (v == 'dark' && readerTexture == 'parchment') {
      readerTexture = 'dark';
      await _prefs.setString(_kReaderTexture, readerTexture);
    } else if (v == 'light' && readerTexture == 'dark') {
      readerTexture = 'parchment';
      await _prefs.setString(_kReaderTexture, readerTexture);
    }
    await _prefs.setString(_kThemeMode, v);
    await _prefs.setBool(_kDark, darkMode);
    _notify();
  }

  Future<void> setDark(bool v) async {
    darkMode = v;
    themeMode = v ? 'dark' : 'light';
    if (v && readerTexture == 'parchment') {
      readerTexture = 'dark';
      await _prefs.setString(_kReaderTexture, readerTexture);
    } else if (!v && readerTexture == 'dark') {
      readerTexture = 'parchment';
      await _prefs.setString(_kReaderTexture, readerTexture);
    }
    await _prefs.setBool(_kDark, v);
    await _prefs.setString(_kThemeMode, themeMode);
    _notify();
  }

  Future<void> setFontSize(double v) async {
    fontSize = v;
    await _prefs.setDouble(_kFontSize, v);
    _notify();
  }

  Future<void> setFontFamily(String v) async {
    fontFamily = v;
    await _prefs.setString(_kFontFamily, v);
    _notify();
  }

  Future<void> setLineHeight(double v) async {
    lineHeight = v;
    await _prefs.setDouble(_kLineHeight, v);
    _notify();
  }

  Future<void> setVerseSpacing(double v) async {
    verseSpacing = v;
    await _prefs.setDouble(_kVerseSpacing, v);
    _notify();
  }

  Future<void> setSideMargin(double v) async {
    sideMargin = v;
    await _prefs.setDouble(_kSideMargin, v);
    _notify();
  }

  Future<void> setParagraphSpacing(double v) async {
    paragraphSpacing = v;
    await _prefs.setDouble(_kParagraphSpacing, v);
    _notify();
  }

  Future<void> setReaderTexture(String v) async {
    readerTexture = v;
    await _prefs.setString(_kReaderTexture, v);
    _notify();
  }

  Future<void> setPalette(String v) async {
    palette = v;
    await _prefs.setString(_kPalette, v);
    _notify();
  }

  Future<void> setShowVerseNumbers(bool v) async {
    showVerseNumbers = v;
    await _prefs.setBool(_kShowVerseNumbers, v);
    _notify();
  }

  Future<void> setVerseNumStyle(String v) async {
    verseNumStyle = v;
    await _prefs.setString(_kVerseNumStyle, v);
    _notify();
  }

  Future<void> setAutoScroll(bool v) async {
    autoScroll = v;
    await _prefs.setBool(_kAutoScroll, v);
    _notify();
  }

  Future<void> setCustomColor(String key, int argb) async {
    customColors[key] = argb;
    await _prefs.setString(_kCustomColors, jsonEncode(customColors));
    _notify();
  }

  Future<void> clearCustomColors() async {
    customColors = {};
    await _prefs.remove(_kCustomColors);
    _notify();
  }

  Future<void> setTtsEngine(String? v) async {
    ttsEngine = v;
    if (v == null) {
      await _prefs.remove(_kTtsEngine);
    } else {
      await _prefs.setString(_kTtsEngine, v);
    }
    _notify();
  }

  Future<void> setTtsLanguage(String? v) async {
    ttsLanguage = v;
    if (v == null) {
      await _prefs.remove(_kTtsLanguage);
    } else {
      await _prefs.setString(_kTtsLanguage, v);
    }
    _notify();
  }

  Future<void> setTtsVoice(String? name, String? locale) async {
    ttsVoiceName = name;
    ttsVoiceLocale = locale;
    if (name == null) {
      await _prefs.remove(_kTtsVoiceName);
      await _prefs.remove(_kTtsVoiceLocale);
    } else {
      await _prefs.setString(_kTtsVoiceName, name);
      if (locale != null) {
        await _prefs.setString(_kTtsVoiceLocale, locale);
      } else {
        await _prefs.remove(_kTtsVoiceLocale);
      }
    }
    _notify();
  }

  Future<void> setTtsRate(double v) async {
    ttsRate = v;
    await _prefs.setDouble(_kTtsRate, v);
    _notify();
  }

  Future<void> setTtsPitch(double v) async {
    ttsPitch = v;
    await _prefs.setDouble(_kTtsPitch, v);
    _notify();
  }

  Future<void> setTtsVolume(double v) async {
    ttsVolume = v;
    await _prefs.setDouble(_kTtsVolume, v);
    _notify();
  }

  Future<void> setPauseBetweenVersesMs(int v) async {
    pauseBetweenVersesMs = v;
    await _prefs.setInt(_kPauseVerses, v);
    _notify();
  }

  Future<void> setPauseBetweenChaptersMs(int v) async {
    pauseBetweenChaptersMs = v;
    await _prefs.setInt(_kPauseChapters, v);
    _notify();
  }

  Future<void> setContinuousReading(bool v) async {
    continuousReading = v;
    await _prefs.setBool(_kContinuousReading, v);
    _notify();
  }

  Future<void> setBackgroundAudio(bool v) async {
    backgroundAudio = v;
    await _prefs.setBool(_kBackgroundAudio, v);
    _notify();
  }

  Future<void> setResumeLastPosition(bool v) async {
    resumeLastPosition = v;
    await _prefs.setBool(_kResumeLastPos, v);
    _notify();
  }

  Future<void> resetAudioDefaults() async {
    ttsRate = 0.45;
    ttsPitch = 1.0;
    ttsVolume = 0.95;
    pauseBetweenVersesMs = 350;
    pauseBetweenChaptersMs = 1200;
    continuousReading = true;
    backgroundAudio = true;
    resumeLastPosition = true;
    ttsVoiceName = null;
    ttsVoiceLocale = null;
    ttsLanguage = null;
    await Future.wait([
      _prefs.setDouble(_kTtsRate, ttsRate),
      _prefs.setDouble(_kTtsPitch, ttsPitch),
      _prefs.setDouble(_kTtsVolume, ttsVolume),
      _prefs.setInt(_kPauseVerses, pauseBetweenVersesMs),
      _prefs.setInt(_kPauseChapters, pauseBetweenChaptersMs),
      _prefs.setBool(_kContinuousReading, continuousReading),
      _prefs.setBool(_kBackgroundAudio, backgroundAudio),
      _prefs.setBool(_kResumeLastPos, resumeLastPosition),
      _prefs.remove(_kTtsVoiceName),
      _prefs.remove(_kTtsVoiceLocale),
      _prefs.remove(_kTtsLanguage),
    ]);
    _notify();
  }

  Future<void> resetThemeDefaults() async {
    themeMode = 'light';
    darkMode = false;
    palette = 'azul_dorado';
    readerTexture = 'parchment';
    fontFamily = 'SerifBible';
    fontSize = 20.0;
    lineHeight = 1.55;
    verseSpacing = 12.0;
    sideMargin = 18.0;
    paragraphSpacing = 8.0;
    showVerseNumbers = true;
    verseNumStyle = 'plain';
    autoScroll = true;
    customColors = {};
    await Future.wait([
      _prefs.setString(_kThemeMode, themeMode),
      _prefs.setBool(_kDark, darkMode),
      _prefs.setString(_kPalette, palette),
      _prefs.setString(_kReaderTexture, readerTexture),
      _prefs.setString(_kFontFamily, fontFamily),
      _prefs.setDouble(_kFontSize, fontSize),
      _prefs.setDouble(_kLineHeight, lineHeight),
      _prefs.setDouble(_kVerseSpacing, verseSpacing),
      _prefs.setDouble(_kSideMargin, sideMargin),
      _prefs.setDouble(_kParagraphSpacing, paragraphSpacing),
      _prefs.setBool(_kShowVerseNumbers, showVerseNumbers),
      _prefs.setString(_kVerseNumStyle, verseNumStyle),
      _prefs.setBool(_kAutoScroll, autoScroll),
      _prefs.remove(_kCustomColors),
    ]);
    _notify();
  }

  Future<void> setPlanDone(String key, bool v) async {
    planDone[key] = v;
    await _prefs.setString(_kPlan, jsonEncode(planDone));
    _notify();
  }

  Future<void> recordGameMatch(GameMatchRecord r) async {
    gameHistory.insert(0, r);
    if (gameHistory.length > 200) {
      gameHistory = gameHistory.sublist(0, 200);
    }
    final key = '${r.gameId}_${r.difficulty}';
    final prev = gameBestScores[key] ?? 0;
    if (r.score > prev) {
      gameBestScores[key] = r.score;
      await _prefs.setString(_kGameBestScores, jsonEncode(gameBestScores));
    }
    await _prefs.setString(_kGameHistory, encodeList(gameHistory, (x) => x.toJson()));
    _notify();
  }

  int bestScoreFor(String gameId, [String? difficulty]) {
    if (difficulty != null) {
      return gameBestScores['${gameId}_$difficulty'] ?? 0;
    }
    int best = 0;
    for (final e in gameBestScores.entries) {
      if (e.key.startsWith('${gameId}_') && e.value > best) {
        best = e.value;
      }
    }
    return best;
  }
}
