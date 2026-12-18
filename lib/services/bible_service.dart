import 'dart:convert';
import 'dart:isolate';
import 'package:flutter/services.dart';
import '../models/bible_models.dart';
import 'app_state.dart';

class BibleService {
  BibleService._();
  static final BibleService instance = BibleService._();

  static const Map<String, String> _singleFileAssets = {
    'kjv': 'assets/bible_kjv/en_kjv.json',
    'pt_aa': 'assets/bible_pt/pt_aa.json',
    'fr_apee': 'assets/bible_fr/fr_apee.json',
  };

  List<BookInfo>? _esBooks;
  final Map<String, List<BookInfo>> _booksCache = {};
  final Map<String, List<dynamic>> _rawCache = {};
  final Map<String, ChapterData> _chapterCache = {};

  String get _activeVersion => AppState.instance.bibleVersion;

  Future<List<BookInfo>> _loadEsBooks() async {
    if (_esBooks != null) return _esBooks!;
    final raw = await rootBundle.loadString('assets/bible/books-index.json');
    final list = (jsonDecode(raw) as List<dynamic>)
        .map((e) => BookInfo.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    _esBooks = list;
    return list;
  }

  Future<List<dynamic>> _loadSingleJsonRaw(String versionId) async {
    final cached = _rawCache[versionId];
    if (cached != null) return cached;
    final assetPath = _singleFileAssets[versionId]!;
    final raw = await rootBundle.loadString(assetPath);
    final decoded = await Isolate.run(() => jsonDecode(raw) as List<dynamic>);
    _rawCache[versionId] = decoded;
    return decoded;
  }

  Future<List<BookInfo>> loadBooks() async {
    final es = await _loadEsBooks();
    final ver = _activeVersion;
    if (!_singleFileAssets.containsKey(ver)) return es;

    final cached = _booksCache[ver];
    if (cached != null) return cached;

    final rawList = await _loadSingleJsonRaw(ver);
    final List<BookInfo> out = [];
    for (int i = 0; i < es.length && i < rawList.length; i++) {
      final base = es[i];
      final kb = rawList[i] as Map<String, dynamic>;
      final chList = kb['chapters'] as List<dynamic>;
      out.add(BookInfo(
        order: base.order,
        folder: base.folder,
        name: (kb['name'] as String?) ?? base.name,
        testament: base.testament,
        chapters: chList.length,
      ));
    }
    _booksCache[ver] = out;
    return out;
  }

  BookInfo? getBookByFolder(String folder) {
    final ver = _activeVersion;
    final books = _singleFileAssets.containsKey(ver) ? (_booksCache[ver] ?? _esBooks) : _esBooks;
    if (books == null) return null;
    for (final b in books) {
      if (b.folder == folder) return b;
    }
    return null;
  }

  Future<ChapterData> loadChapter(String folder, int chapter) async {
    final ver = _activeVersion;
    final key = '$ver|$folder|$chapter';
    final cached = _chapterCache[key];
    if (cached != null) return cached;

    if (_singleFileAssets.containsKey(ver)) {
      final books = await loadBooks();
      final idx = books.indexWhere((b) => b.folder == folder);
      final book = idx >= 0 ? books[idx] : books.first;
      final rawList = await _loadSingleJsonRaw(ver);
      final kb = rawList[idx >= 0 ? idx : 0] as Map<String, dynamic>;
      final chList = kb['chapters'] as List<dynamic>;
      final chIdx = (chapter - 1).clamp(0, chList.length - 1);
      final verseStrings = chList[chIdx] as List<dynamic>;
      final verses = List<Verse>.generate(
        verseStrings.length,
        (i) => Verse(number: i + 1, text: verseStrings[i].toString().trim()),
      );
      final data = ChapterData(
        bookName: book.name,
        bookFolder: folder,
        chapter: chIdx + 1,
        numChapters: book.chapters,
        verses: verses,
      );
      _chapterCache[key] = data;
      return data;
    }

    final raw = await rootBundle.loadString('assets/bible/$folder/$folder-$chapter.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final verses = (j['vers'] as List<dynamic>)
        .map((e) => Verse.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.number.compareTo(b.number));
    final books = await _loadEsBooks();
    final book = books.firstWhere(
      (b) => b.folder == folder,
      orElse: () => BookInfo(
        order: 0,
        folder: folder,
        name: j['name'] as String? ?? folder,
        testament: (j['testament'] as String?) ?? 'old',
        chapters: (j['num_chapters'] as int?) ?? 1,
      ),
    );
    final data = ChapterData(
      bookName: book.name,
      bookFolder: folder,
      chapter: chapter,
      numChapters: book.chapters,
      verses: verses,
    );
    _chapterCache[key] = data;
    return data;
  }

  Future<Verse?> getVerse(String folder, int chapter, int verse) async {
    final c = await loadChapter(folder, chapter);
    for (final v in c.verses) {
      if (v.number == verse) return v;
    }
    return null;
  }
}
