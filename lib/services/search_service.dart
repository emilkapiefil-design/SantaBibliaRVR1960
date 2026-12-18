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

  const SearchResultItem({
    required this.book,
    required this.chapter,
    required this.verse,
    required this.text,
    required this.normalizedText,
  });
}

class SearchService {
  SearchService._();
  static final SearchService instance = SearchService._();

  final List<SearchResultItem> _index = [];
  String? _indexedVersion;
  bool _indexing = false;

  bool get isIndexed => _indexedVersion == AppState.instance.bibleVersion;

  static String normalize(String s) {
    return s
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('à', 'a')
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ï', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n');
  }

  Future<void> ensureIndexed() async {
    final ver = AppState.instance.bibleVersion;
    if (_indexedVersion == ver || _indexing) return;
    _indexing = true;
    try {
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
      final texts = rawItems.map((e) => e.$4).toList(growable: false);
      final normalized = await Isolate.run(() => texts.map(normalize).toList(growable: false));
      _index.clear();
      for (int i = 0; i < rawItems.length; i++) {
        final item = rawItems[i];
        _index.add(SearchResultItem(
          book: item.$1,
          chapter: item.$2,
          verse: item.$3,
          text: item.$4,
          normalizedText: normalized[i],
        ));
      }
      _indexedVersion = ver;
    } finally {
      _indexing = false;
    }
  }

  Future<List<SearchResultItem>> search(String rawQuery, {String? filterBookFolder, int maxResults = 250}) async {
    final q = rawQuery.trim();
    if (q.isEmpty) return [];

    final books = await BibleService.instance.loadBooks();

    // 1. Check reference query: e.g. "Juan 3:16", "1 Corintios 13:4", "Salmos 23"
    final ref = _tryParseRef(q, books);
    if (ref != null) {
      final ch = await BibleService.instance.loadChapter(ref.book.folder, ref.chapter);
      final out = <SearchResultItem>[];
      for (final v in ch.verses) {
        if (ref.verse == null || v.number == ref.verse) {
          out.add(SearchResultItem(
            book: ref.book,
            chapter: ref.chapter,
            verse: v.number,
            text: v.text,
            normalizedText: normalize(v.text),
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
        if (!item.normalizedText.contains(tok) && !normalize(item.book.name).contains(tok)) {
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
    if (chapter == null) return null;

    BookInfo? book;
    for (final b in books) {
      final bn = normalize(b.name);
      final bf = normalize(b.folder);
      if (bn == name || bf == name || bn.startsWith(name) || name.startsWith(bn)) {
        book = b;
        break;
      }
    }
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
