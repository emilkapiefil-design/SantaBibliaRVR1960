import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/bible_models.dart';
import 'app_state.dart';
import 'bible_service.dart';
import 'bible_versions_service.dart';

class TtsService extends ChangeNotifier {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool _available = false;
  bool _speaking = false;
  bool _paused = false;
  bool _testing = false;
  int _playbackToken = 0;

  String? _currentWord;
  int _wordStart = 0;
  int _wordEnd = 0;

  String? _bookFolder;
  String? _bookName;
  int _chapter = 1;
  int _currentVerseNumber = 1;
  List<Verse> _queue = [];
  int _queueIndex = 0;

  List<dynamic> engines = [];
  List<dynamic> languages = [];
  List<Map<String, dynamic>> voices = [];
  String? defaultEngine;
  String? lastError;

  VoidCallback? onChapterChanged;

  bool get isAvailable => _available;
  bool get isSpeaking => _speaking;
  bool get isPaused => _paused;
  bool get isTesting => _testing;
  String? get currentWord => _currentWord;
  int get wordStart => _wordStart;
  int get wordEnd => _wordEnd;
  int get currentVerseNumber => _currentVerseNumber;
  String? get currentBookFolder => _bookFolder;
  int get currentChapter => _chapter;

  bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> init() async {
    if (_initialized) return;
    try {
      await _tts.awaitSpeakCompletion(false);
      if (_isIOS) {
        try {
          await _tts.setSharedInstance(true);
          await _tts.setIosAudioCategory(
            IosTextToSpeechAudioCategory.playback,
            [
              IosTextToSpeechAudioCategoryOptions.allowBluetooth,
              IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
              IosTextToSpeechAudioCategoryOptions.mixWithOthers,
              IosTextToSpeechAudioCategoryOptions.duckOthers,
            ],
            IosTextToSpeechAudioMode.voicePrompt,
          );
        } catch (_) {}
      }
      await _refreshDeviceCapabilities();
      await _applySavedSettings();

      _tts.setStartHandler(() {
        _speaking = true;
        _paused = false;
        notifyListeners();
      });

      _tts.setProgressHandler((String text, int start, int end, String word) {
        _currentWord = word;
        _wordStart = start;
        _wordEnd = end;
        notifyListeners();
      });

      _tts.setCompletionHandler(() async {
        _currentWord = null;
        if (_testing) {
          _testing = false;
          _speaking = false;
          notifyListeners();
          return;
        }
        if (!_speaking || _paused) return;
        await _advanceQueue();
      });

      _tts.setCancelHandler(() {
        _speaking = false;
        _testing = false;
        _currentWord = null;
        notifyListeners();
      });

      _tts.setErrorHandler((msg) {
        lastError = '$msg';
        _speaking = false;
        _testing = false;
        _currentWord = null;
        notifyListeners();
      });

      _available = true;
      _initialized = true;
    } catch (e) {
      lastError = '$e';
      _available = false;
    }
    notifyListeners();
  }

  Future<void> _refreshDeviceCapabilities() async {
    if (_isAndroid) {
      try {
        final eng = await _tts.getEngines;
        engines = (eng as List?) ?? [];
      } catch (_) {
        engines = [];
      }
      try {
        defaultEngine = await _tts.getDefaultEngine;
      } catch (_) {}
    } else {
      engines = [];
      defaultEngine = _isIOS ? 'AVSpeechSynthesizer' : null;
    }
    try {
      final langs = await _tts.getLanguages;
      languages = (langs as List?) ?? [];
    } catch (_) {
      languages = [];
    }
    try {
      final vs = await _tts.getVoices;
      if (vs is List) {
        voices = vs.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {
      voices = [];
    }
  }

  Future<void> refreshCapabilities() async {
    await _refreshDeviceCapabilities();
    notifyListeners();
  }

  Future<void> _applySavedSettings() async {
    final s = AppState.instance;
    if (_isAndroid && s.ttsEngine != null && engines.contains(s.ttsEngine)) {
      try {
        await _tts.setEngine(s.ttsEngine!);
      } catch (_) {}
    }

    // Respect user's explicit ttsLanguage if set; otherwise match active Bible or UI language.
    final activeBible = BibleVersionsService.instance.byId(s.bibleVersion);
    final fallbackPrefix = activeBible.languageCode.toLowerCase();
    String targetLang = s.ttsLanguage ??
        _findInstalledLanguage(fallbackPrefix) ??
        (fallbackPrefix == 'en' ? 'en-US' : 'es-ES');

    try {
      await _tts.setLanguage(targetLang);
    } catch (_) {}

    if (s.ttsVoiceName != null && s.ttsVoiceLocale != null) {
      try {
        await _tts.setVoice({'name': s.ttsVoiceName!, 'locale': s.ttsVoiceLocale!});
      } catch (_) {}
    }

    try {
      await _tts.setSpeechRate(s.ttsRate);
      await _tts.setPitch(s.ttsPitch);
      await _tts.setVolume(s.ttsVolume);
    } catch (_) {}
  }

  String? _findInstalledLanguage(String prefix) {
    final p = prefix.toLowerCase();
    for (final l in languages) {
      if (l != null && l.toString().toLowerCase().startsWith(p)) {
        return l.toString();
      }
    }
    return null;
  }

  /// Syncs TTS language with a language code ('es', 'en', 'pt', 'fr') using real device locales.
  Future<void> syncWithLanguageCode(String langCode) async {
    await init();
    final matched = _findInstalledLanguage(langCode);
    if (matched != null) {
      await AppState.instance.setTtsLanguage(matched);
      await AppState.instance.setTtsVoice(null, null);
      try {
        await _tts.setLanguage(matched);
      } catch (_) {}
      notifyListeners();
    }
  }

  Future<void> setEngine(String engine) async {
    if (!_isAndroid) return;
    await _tts.setEngine(engine);
    await AppState.instance.setTtsEngine(engine);
    await _refreshDeviceCapabilities();
    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    await _tts.setLanguage(language);
    await AppState.instance.setTtsLanguage(language);
    notifyListeners();
  }

  Future<void> setVoice(String name, String locale) async {
    await _tts.setVoice({'name': name, 'locale': locale});
    await AppState.instance.setTtsVoice(name, locale);
    notifyListeners();
  }

  Future<void> speakChapter({
    required String bookFolder,
    required String bookName,
    required int chapter,
    required List<Verse> verses,
    int startFromVerse = 1,
  }) async {
    final token = ++_playbackToken;
    await init();
    if (!_available || verses.isEmpty || token != _playbackToken) return;

    // Prevent duplicate playback
    await _tts.stop();
    if (token != _playbackToken) return;
    await _applySavedSettings();
    if (token != _playbackToken) return;

    _testing = false;
    _paused = false;
    _bookFolder = bookFolder;
    _bookName = bookName;
    _chapter = chapter;
    _queue = verses.where((v) => v.number >= startFromVerse).toList();
    if (_queue.isEmpty) _queue = List<Verse>.from(verses);
    _queueIndex = 0;

    await _speakCurrentQueueItem();
  }

  Future<void> _speakCurrentQueueItem() async {
    if (_queueIndex < 0 || _queueIndex >= _queue.length) {
      _speaking = false;
      notifyListeners();
      return;
    }
    final v = _queue[_queueIndex];
    _currentVerseNumber = v.number;
    _speaking = true;
    _currentWord = null;

    if (_bookFolder != null && _bookName != null) {
      await AppState.instance.saveProgress(ReadingProgress(
        bookFolder: _bookFolder!,
        bookName: _bookName!,
        chapter: _chapter,
        verse: v.number,
        text: v.text,
        updatedAt: DateTime.now().toIso8601String(),
      ));
    }

    notifyListeners();
    final s = AppState.instance;
    try {
      await _tts.setSpeechRate(s.ttsRate);
      await _tts.setPitch(s.ttsPitch);
      await _tts.setVolume(s.ttsVolume);
      // Speak ONLY the biblical verse text (no book/chapter/verse numbers)
      await _tts.speak(v.text);
    } catch (e) {
      lastError = '$e';
      _speaking = false;
      notifyListeners();
    }
  }

  Future<void> _advanceQueue() async {
    final token = _playbackToken;
    final s = AppState.instance;
    if (_queueIndex < _queue.length - 1) {
      if (s.pauseBetweenVersesMs > 0) {
        await Future.delayed(Duration(milliseconds: s.pauseBetweenVersesMs));
      }
      if (!_speaking || _paused || token != _playbackToken) return;
      _queueIndex++;
      await _speakCurrentQueueItem();
      return;
    }

    if (!s.continuousReading || _bookFolder == null) {
      _speaking = false;
      notifyListeners();
      return;
    }

    // Advance to next chapter or next book automatically
    final books = await BibleService.instance.loadBooks();
    final idx = books.indexWhere((b) => b.folder == _bookFolder);
    if (idx < 0) {
      _speaking = false;
      notifyListeners();
      return;
    }
    final currentBook = books[idx];
    String nextFolder = currentBook.folder;
    String nextName = currentBook.name;
    int nextChapter = _chapter + 1;

    if (nextChapter > currentBook.chapters) {
      if (idx + 1 < books.length) {
        final nb = books[idx + 1];
        nextFolder = nb.folder;
        nextName = nb.name;
        nextChapter = 1;
      } else {
        _speaking = false;
        notifyListeners();
        return;
      }
    }

    if (s.pauseBetweenChaptersMs > 0) {
      await Future.delayed(Duration(milliseconds: s.pauseBetweenChaptersMs));
    }
    if (!_speaking || _paused || token != _playbackToken) return;

    final data = await BibleService.instance.loadChapter(nextFolder, nextChapter);
    _bookFolder = nextFolder;
    _bookName = nextName;
    _chapter = nextChapter;
    _queue = List<Verse>.from(data.verses);
    _queueIndex = 0;
    onChapterChanged?.call();
    await _speakCurrentQueueItem();
  }

  Future<void> pause() async {
    if (!_speaking) return;
    _playbackToken++;
    _paused = true;
    _speaking = false;
    await _tts.stop();
    notifyListeners();
  }

  Future<void> resume() async {
    if (!_paused || _queue.isEmpty) return;
    _playbackToken++;
    _paused = false;
    await _speakCurrentQueueItem();
  }

  Future<void> stop() async {
    _playbackToken++;
    _speaking = false;
    _paused = false;
    _testing = false;
    _currentWord = null;
    await _tts.stop();
    notifyListeners();
  }

  Future<void> nextVerse() async {
    if (_queueIndex < _queue.length - 1) {
      _playbackToken++;
      await _tts.stop();
      _queueIndex++;
      await _speakCurrentQueueItem();
    }
  }

  Future<void> prevVerse() async {
    if (_queueIndex > 0) {
      _playbackToken++;
      await _tts.stop();
      _queueIndex--;
      await _speakCurrentQueueItem();
    }
  }

  Future<void> testVoice({String? overrideLang, Map<String, String>? overrideVoice}) async {
    final token = ++_playbackToken;
    await init();
    if (token != _playbackToken) return;
    await _tts.stop();
    if (token != _playbackToken) return;
    final s = AppState.instance;
    if (overrideLang != null) await _tts.setLanguage(overrideLang);
    if (overrideVoice != null) await _tts.setVoice(overrideVoice);
    await _tts.setSpeechRate(s.ttsRate);
    await _tts.setPitch(s.ttsPitch);
    await _tts.setVolume(s.ttsVolume);

    final lang = (overrideLang ?? s.ttsLanguage ?? 'es-ES').toLowerCase();
    String sample;
    if (lang.startsWith('en')) {
      sample = 'In the beginning God created the heaven and the earth.';
    } else if (lang.startsWith('pt')) {
      sample = 'No princípio criou Deus os céus e a terra.';
    } else if (lang.startsWith('fr')) {
      sample = 'Au commencement, Dieu créa les cieux et la terre.';
    } else {
      sample = 'En el principio creó Dios los cielos y la tierra.';
    }
    _testing = true;
    _speaking = true;
    notifyListeners();
    await _tts.speak(sample);
  }
}
