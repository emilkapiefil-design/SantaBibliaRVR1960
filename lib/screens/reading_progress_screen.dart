import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../services/bible_service.dart';
import '../services/search_service.dart';
import '../theme/app_theme.dart';
import 'reader_screen.dart';

class ReadingProgressScreen extends StatefulWidget {
  const ReadingProgressScreen({super.key});
  @override
  State<ReadingProgressScreen> createState() => _ReadingProgressScreenState();
}

class _ReadingProgressScreenState extends State<ReadingProgressScreen> {
  final _q = TextEditingController();
  List<BookInfo> _books = [];
  bool _loading = true;
  String? _expandedFolder;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final books = await BibleService.instance.loadBooks();
    if (!mounted) return;
    setState(() {
      _books = books;
      _expandedFolder = AppState.instance.progress.bookFolder;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final s = AppState.instance;
    final q = SearchService.normalize(_q.text.trim());
    final filtered = q.isEmpty
        ? _books
        : _books.where((b) => SearchService.normalize(b.name).contains(q) || b.folder.contains(q)).toList();

    int totalChapters = 0;
    int totalRead = 0;
    for (final b in _books) {
      totalChapters += b.chapters;
      totalRead += s.readCountForBook(b.folder);
    }

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : const Color(0xFFF7F0DE),
      appBar: AppBar(
        title: Text(AppStrings.t('book_progress'), style: const TextStyle(fontFamily: 'SerifBible', fontWeight: FontWeight.w800)),
      ),
      body: Container(
        decoration: dark
            ? BoxDecoration(color: pal.scaffoldDark)
            : const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/parchment_bg.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
        child: _loading
            ? Center(child: CircularProgressIndicator(color: pal.accent))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [pal.secondary, pal.primary]),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: pal.accent, width: 1.2),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.auto_stories_rounded, color: pal.accent, size: 30),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(AppStrings.t('progress'), style: TextStyle(color: pal.accent, fontWeight: FontWeight.w800, fontSize: 14)),
                              Text(
                                '$totalRead ${AppStrings.t('of_connector')} $totalChapters ${AppStrings.t('chapters_read_summary')}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _q,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: '${AppStrings.t('search')}...',
                      prefixIcon: Icon(Icons.search, color: pal.button),
                      filled: true,
                      fillColor: dark ? pal.secondary : Colors.white.withValues(alpha: 0.94),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final b in filtered) _buildBookItem(b, s, pal, dark),
                ],
              ),
      ),
    );
  }

  Widget _buildBookItem(BookInfo b, AppState s, AppPalette pal, bool dark) {
    final readCount = s.readCountForBook(b.folder);
    final completed = readCount >= b.chapters;
    final pct = b.chapters == 0 ? 0.0 : (readCount / b.chapters).clamp(0.0, 1.0);
    final isExpanded = _expandedFolder == b.folder;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: dark ? pal.secondary : Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isExpanded ? pal.accent : pal.accent.withValues(alpha: 0.45), width: isExpanded ? 1.5 : 1),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _expandedFolder = isExpanded ? null : b.folder),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      b.name.toUpperCase(),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: dark ? Colors.white : pal.primary,
                      ),
                    ),
                  ),
                  Text(
                    '$readCount ${AppStrings.t('of_connector')} ${b.chapters}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: dark ? pal.accent : pal.button,
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (completed)
                    const Icon(Icons.check_circle_rounded, color: Colors.green, size: 22)
                  else
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        value: pct,
                        strokeWidth: 2.8,
                        backgroundColor: Colors.grey.withValues(alpha: 0.25),
                        color: Colors.green,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.05,
                ),
                itemCount: b.chapters,
                itemBuilder: (_, idx) {
                  final ch = idx + 1;
                  final isRead = s.isChapterRead(b.folder, ch);
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReaderScreen(initialFolder: b.folder, initialChapter: ch),
                        ),
                      ).then((_) {
                        if (mounted) setState(() {});
                      });
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isRead ? Colors.green.shade600 : (dark ? pal.primary : const Color(0xFFEDE4CE)),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isRead ? Colors.green.shade300 : pal.accent.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        '$ch',
                        style: TextStyle(
                          color: isRead ? Colors.white : (dark ? Colors.white70 : pal.primary),
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
