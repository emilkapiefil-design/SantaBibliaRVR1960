import 'dart:isolate';
import '../models/bible_models.dart';
import 'app_state.dart';
import 'bible_service.dart';

class SearchResultItem {
  final BookInfo book;
  final int chapter;
  final int verse;
  final String text;
  final String normalizedText;
  final String normalizedBookName;

  const SearchResultItem({
    required this.book,
    required this.chapter,
    required this.verse,
    required this.text,
    required this.normalizedText,
    required this.normalizedBookName,
  });
}

class SearchService {
  SearchService._();
  static final SearchService instance = SearchService._();

  final List<SearchResultItem> _index = [];
  String? _indexedVersion;
  Future<void>? _indexingFuture;
  String? _indexingVersion;

  bool get isIndexed => _indexedVersion == AppState.instance.bibleVersion;

  static String normalize(String s) {
    return s
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('à', 'a')
        .replaceAll('â', 'a')
        .replaceAll('ã', 'a')
        .replaceAll('ä', 'a')
        .replaceAll('ç', 'c')
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('ë', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ì', 'i')
        .replaceAll('î', 'i')
        .replaceAll('ï', 'i')
        .replaceAll('ñ', 'n')
        .replaceAll('ó', 'o')
        .replaceAll('ò', 'o')
        .replaceAll('ô', 'o')
        .replaceAll('õ', 'o')
        .replaceAll('ö', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ù', 'u')
        .replaceAll('û', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ý', 'y')
        .replaceAll('ÿ', 'y')
        .replaceAll('œ', 'oe')
        .replaceAll('æ', 'ae');
  }

  Future<void> ensureIndexed() async {
    final ver = AppState.instance.bibleVersion;
    if (_indexedVersion == ver) return;
    if (_indexingFuture != null && _indexingVersion == ver) {
      await _indexingFuture;
      return;
    }
    if (_indexingFuture != null) {
      await _indexingFuture;
      if (_indexedVersion == AppState.instance.bibleVersion) return;
    }

    _indexingVersion = ver;
    final future = _buildIndex(ver);
    _indexingFuture = future;
    try {
      await future;
    } finally {
      if (identical(_indexingFuture, future)) {
        _indexingFuture = null;
        _indexingVersion = null;
      }
    }
  }

  Future<void> _buildIndex(String ver) async {
    final books = await BibleService.instance.loadBooks();
    final rawItems = <(BookInfo, int, int, String)>[];
    for (final b in books) {
      for (int ch = 1; ch <= b.chapters; ch++) {
        final data = await BibleService.instance.loadChapter(b.folder, ch);
        for (final v in data.verses) {
          rawItems.add((b, ch, v.number, v.text));
        }
      }
    }
    // Abort stale write if active version changed while loading chapters.
    if (AppState.instance.bibleVersion != ver) return;

    final texts = rawItems.map((e) => e.$4).toList(growable: false);
    final normalized = await Isolate.run(() => texts.map(normalize).toList(growable: false));
    if (AppState.instance.bibleVersion != ver) return;

    final bookNormCache = <String, String>{};
    for (final b in books) {
      bookNormCache[b.folder] = normalize(b.name);
    }

    _index.clear();
    for (int i = 0; i < rawItems.length; i++) {
      final item = rawItems[i];
      final book = item.$1;
      _index.add(SearchResultItem(
        book: book,
        chapter: item.$2,
        verse: item.$3,
        text: item.$4,
        normalizedText: normalized[i],
        normalizedBookName: bookNormCache[book.folder] ?? normalize(book.name),
      ));
    }
    _indexedVersion = ver;
  }

  Future<List<SearchResultItem>> search(String rawQuery, {String? filterBookFolder, int maxResults = 250}) async {
    final q = rawQuery.trim();
    if (q.isEmpty) return [];

    final books = await BibleService.instance.loadBooks();

    // 1. Check reference query: e.g. "Juan 3:16", "1 Corintios 13:4", "Salmos 23"
    final ref = _tryParseRef(q, books);
    if (ref != null) {
      final ch = await BibleService.instance.loadChapter(ref.book.folder, ref.chapter);
      final bookNorm = normalize(ref.book.name);
      final out = <SearchResultItem>[];
      for (final v in ch.verses) {
        if (ref.verse == null || v.number == ref.verse) {
          out.add(SearchResultItem(
            book: ref.book,
            chapter: ref.chapter,
            verse: v.number,
            text: v.text,
            normalizedText: normalize(v.text),
            normalizedBookName: bookNorm,
          ));
          if (ref.verse != null) break;
        }
      }
      return out;
    }

    // 2. Ensure full local index is built (cached in memory for instant subsequent searches)
    await ensureIndexed();

    final nq = normalize(q);
    final tokens = nq.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    final out = <SearchResultItem>[];

    for (final item in _index) {
      if (filterBookFolder != null && item.book.folder != filterBookFolder) continue;
      bool matchesAll = true;
      for (final tok in tokens) {
        if (!item.normalizedText.contains(tok) && !item.normalizedBookName.contains(tok)) {
          matchesAll = false;
          break;
        }
      }
      if (matchesAll) {
        out.add(item);
        if (out.length >= maxResults) break;
      }
    }
    return out;
  }

  _ParsedRef? _tryParseRef(String q, List<BookInfo> books) {
    final m = RegExp(r'^(.+?)\s+(\d+)(?::(\d+))?$').firstMatch(q.trim());
    if (m == null) return null;
    final name = normalize(m.group(1)!.trim());
    final chapter = int.tryParse(m.group(2)!);
    final verse = m.group(3) != null ? int.tryParse(m.group(3)!) : null;
    if (chapter == null || name.isEmpty) return null;

    BookInfo? exact;
    BookInfo? prefix;
    for (final b in books) {
      final bn = normalize(b.name);
      final bf = normalize(b.folder);
      if (bn == name || bf == name) {
        exact = b;
        break;
      }
      if (prefix == null && name.length >= 3 && (bn.startsWith(name) || bf.startsWith(name))) {
        prefix = b;
      }
    }
    final book = exact ?? prefix;
    if (book == null || chapter < 1 || chapter > book.chapters) return null;
    return _ParsedRef(book: book, chapter: chapter, verse: verse);
  }
}

class _ParsedRef {
  final BookInfo book;
  final int chapter;
  final int? verse;
  _ParsedRef({required this.book, required this.chapter, this.verse});
}
