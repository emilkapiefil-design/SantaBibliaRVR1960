import 'dart:convert';

class BookInfo {
  final int order;
  final String folder;
  final String name;
  final String testament; // old/new
  final int chapters;

  const BookInfo({
    required this.order,
    required this.folder,
    required this.name,
    required this.testament,
    required this.chapters,
  });

  factory BookInfo.fromJson(Map<String, dynamic> j) => BookInfo(
        order: j['order'] as int,
        folder: j['folder'] as String,
        name: j['name'] as String,
        testament: j['testament'] as String,
        chapters: j['chapters'] as int,
      );

  bool get isOld => testament == 'old';
}

class Verse {
  final int number;
  final String text;
  final String? study;

  const Verse({required this.number, required this.text, this.study});

  factory Verse.fromJson(Map<String, dynamic> j) => Verse(
        number: j['number'] as int,
        text: (j['verse'] as String).trim(),
        study: j['study'] as String?,
      );
}

class ChapterData {
  final String bookName;
  final String bookFolder;
  final int chapter;
  final int numChapters;
  final List<Verse> verses;

  const ChapterData({
    required this.bookName,
    required this.bookFolder,
    required this.chapter,
    required this.numChapters,
    required this.verses,
  });
}

class FavoriteVerse {
  final String bookFolder;
  final String bookName;
  final int chapter;
  final int verse;
  final String text;
  final String savedAt; // ISO
  final String note;
  final String collection;

  const FavoriteVerse({
    required this.bookFolder,
    required this.bookName,
    required this.chapter,
    required this.verse,
    required this.text,
    required this.savedAt,
    this.note = '',
    this.collection = '',
  });

  String get ref => '$bookName $chapter:$verse';
  String get key => '$bookFolder|$chapter|$verse';

  Map<String, dynamic> toJson() => {
        'bookFolder': bookFolder,
        'bookName': bookName,
        'chapter': chapter,
        'verse': verse,
        'text': text,
        'savedAt': savedAt,
        'note': note,
        'collection': collection,
      };

  factory FavoriteVerse.fromJson(Map<String, dynamic> j) => FavoriteVerse(
        bookFolder: j['bookFolder'],
        bookName: j['bookName'],
        chapter: j['chapter'],
        verse: j['verse'],
        text: j['text'],
        savedAt: j['savedAt'],
        note: (j['note'] as String?) ?? '',
        collection: (j['collection'] as String?) ?? '',
      );
}

class NoteItem {
  final String id;
  final String title;
  final String content;
  final String? bookFolder;
  final String? bookName;
  final int? chapter;
  final int? verse;
  final String createdAt;
  final String updatedAt;

  const NoteItem({
    required this.id,
    required this.title,
    required this.content,
    this.bookFolder,
    this.bookName,
    this.chapter,
    this.verse,
    required this.createdAt,
    required this.updatedAt,
  });

  String get ref => (bookName != null && chapter != null)
      ? '$bookName $chapter${verse != null ? ':$verse' : ''}'
      : '';

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'bookFolder': bookFolder,
        'bookName': bookName,
        'chapter': chapter,
        'verse': verse,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory NoteItem.fromJson(Map<String, dynamic> j) => NoteItem(
        id: j['id'],
        title: j['title'] ?? '',
        content: j['content'] ?? '',
        bookFolder: j['bookFolder'],
        bookName: j['bookName'],
        chapter: j['chapter'],
        verse: j['verse'],
        createdAt: j['createdAt'],
        updatedAt: j['updatedAt'],
      );
}

class HistoryEntry {
  final String bookFolder;
  final String bookName;
  final int chapter;
  final int verse;
  final String text;
  final String visitedAt;

  const HistoryEntry({
    required this.bookFolder,
    required this.bookName,
    required this.chapter,
    required this.verse,
    required this.text,
    required this.visitedAt,
  });

  String get ref => '$bookName $chapter:$verse';
  Map<String, dynamic> toJson() => {
        'bookFolder': bookFolder,
        'bookName': bookName,
        'chapter': chapter,
        'verse': verse,
        'text': text,
        'visitedAt': visitedAt,
      };
  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
        bookFolder: j['bookFolder'],
        bookName: j['bookName'],
        chapter: j['chapter'],
        verse: j['verse'],
        text: j['text'] ?? '',
        visitedAt: j['visitedAt'],
      );
}

class ReadingProgress {
  final String bookFolder;
  final String bookName;
  final int chapter;
  final int verse;
  final String text;
  final String updatedAt;

  const ReadingProgress({
    required this.bookFolder,
    required this.bookName,
    required this.chapter,
    required this.verse,
    required this.text,
    required this.updatedAt,
  });

  String get ref => '$bookName $chapter:$verse';

  Map<String, dynamic> toJson() => {
        'bookFolder': bookFolder,
        'bookName': bookName,
        'chapter': chapter,
        'verse': verse,
        'text': text,
        'updatedAt': updatedAt,
      };
  factory ReadingProgress.fromJson(Map<String, dynamic> j) => ReadingProgress(
        bookFolder: j['bookFolder'],
        bookName: j['bookName'],
        chapter: j['chapter'],
        verse: j['verse'],
        text: j['text'] ?? '',
        updatedAt: j['updatedAt'],
      );

  static ReadingProgress get fallback => ReadingProgress(
        bookFolder: 'genesis',
        bookName: 'Génesis',
        chapter: 1,
        verse: 1,
        text: 'En el principio creó Dios los cielos y la tierra.',
        updatedAt: DateTime.now().toIso8601String(),
      );
}

String encodeList<T>(List<T> items, Map<String, dynamic> Function(T) toJson) =>
    jsonEncode(items.map(toJson).toList());

List<T> decodeList<T>(String? raw, T Function(Map<String, dynamic>) fromJson) {
  if (raw == null || raw.isEmpty) return [];
  try {
    final list = jsonDecode(raw) as List<dynamic>;
    final out = <T>[];
    for (final e in list) {
      try {
        if (e is Map<String, dynamic>) {
          out.add(fromJson(e));
        } else if (e is Map) {
          out.add(fromJson(Map<String, dynamic>.from(e)));
        }
      } catch (_) {}
    }
    return out;
  } catch (_) {
    return [];
  }
}
