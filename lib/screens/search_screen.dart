import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/bible_service.dart';
import '../services/search_service.dart';
import '../theme/app_theme.dart';
import 'reader_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _c = TextEditingController();
  List<BookInfo> _books = [];
  String? _filterBook;
  List<SearchResultItem> _results = [];
  bool _searching = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _books = await BibleService.instance.loadBooks();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _c.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _searching = true;
      _results = [];
      _status = AppStrings.t('searching');
    });

    try {
      final out = await SearchService.instance.search(q, filterBookFolder: _filterBook);
      if (!mounted) return;
      setState(() {
        _results = out;
        _searching = false;
        _status = out.isEmpty
            ? '${AppStrings.t('no_results')}: "$q".'
            : '${out.length}${out.length == 250 ? '+' : ''} — "$q"';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _status = '${AppStrings.t('no_results')}: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final query = _c.text.trim();

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('search_verses'), style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'SerifBible'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _c,
                    decoration: InputDecoration(
                      hintText: AppStrings.t('search_hint'),
                      prefixIcon: Icon(Icons.search_rounded, color: pal.button),
                      filled: true,
                      fillColor: dark ? pal.secondary : Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
                  onPressed: _searching ? null : _search,
                  child: Text(AppStrings.t('search')),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String?>(
              initialValue: _filterBook,
              decoration: InputDecoration(isDense: true, border: const OutlineInputBorder(), labelText: AppStrings.t('filter_by_book')),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(AppStrings.t('all_books'))),
                ..._books.map((b) => DropdownMenuItem<String?>(value: b.folder, child: Text(b.name))),
              ],
              onChanged: (v) => setState(() => _filterBook = v),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(alignment: Alignment.centerLeft, child: Text(_status ?? AppStrings.t('search_prompt'), style: const TextStyle(fontSize: 12))),
          ),
          const SizedBox(height: 6),
          if (_searching) LinearProgressIndicator(color: pal.accent),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _results.length,
              itemBuilder: (context, i) {
                final r = _results[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: dark ? pal.secondary : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: pal.accent.withValues(alpha: 0.45)),
                  ),
                  child: ListTile(
                    title: Text('${r.book.name} ${r.chapter}:${r.verse}', style: TextStyle(color: pal.button, fontWeight: FontWeight.w800)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _highlightedSnippet(r.text, query, dark, pal),
                    ),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReaderScreen(initialFolder: r.book.folder, initialChapter: r.chapter, initialVerse: r.verse))),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _highlightedSnippet(String text, String query, bool dark, AppPalette pal) {
    final normText = SearchService.normalize(text);
    final normQ = SearchService.normalize(query);
    final idx = normQ.isEmpty ? -1 : normText.indexOf(normQ);
    final base = TextStyle(color: dark ? const Color(0xFFEDE6D6) : const Color(0xFF2D2A24), height: 1.4);
    if (idx < 0 || idx + normQ.length > text.length) {
      return Text(text, maxLines: 3, overflow: TextOverflow.ellipsis, style: base);
    }
    return RichText(
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: base,
        children: [
          if (idx > 0) TextSpan(text: text.substring(0, idx)),
          TextSpan(
            text: text.substring(idx, idx + normQ.length),
            style: base.copyWith(backgroundColor: pal.accent.withValues(alpha: 0.45), fontWeight: FontWeight.w800),
          ),
          if (idx + normQ.length < text.length) TextSpan(text: text.substring(idx + normQ.length)),
        ],
      ),
    );
  }
}
