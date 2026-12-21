import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/bible_service.dart';
import '../services/search_service.dart';
import '../theme/app_theme.dart';
import 'reader_screen.dart';
import 'testament_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _q = TextEditingController();
  List<BookInfo> _books = [];
  List<BookInfo> _filtered = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    _q.addListener(_apply);
  }

  Future<void> _load() async {
    final books = await BibleService.instance.loadBooks();
    if (!mounted) return;
    setState(() { _books = books; _filtered = books; _loading = false; });
  }

  void _apply() {
    final t = SearchService.normalize(_q.text.trim());
    setState(() {
      _filtered = t.isEmpty
          ? _books
          : _books.where((b) => SearchService.normalize(b.name).contains(t) || b.folder.contains(t)).toList();
    });
  }

  @override
  void dispose() { _q.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final old = _filtered.where((b) => b.isOld).toList();
    final neu = _filtered.where((b) => !b.isOld).toList();
    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(
        title: Column(children: [
          Text(AppStrings.t('app_full_title').toUpperCase(), style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: pal.accent.withValues(alpha: 0.85))),
          Text(AppStrings.t('nav_library'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, fontFamily: 'SerifBible')),
        ]),
      ),
      body: _loading ? Center(child: CircularProgressIndicator(color: pal.accent)) : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _searchField(_q, '${AppStrings.t('search')} ${AppStrings.t('book').toLowerCase()}...', dark, pal),
          const SizedBox(height: 16),
          _banner(context, AppStrings.t('old_testament_flat'), '39 ${AppStrings.t('books')}', Icons.menu_book_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TestamentScreen(testament: 'old'))), pal),
          const SizedBox(height: 10),
          _bookGrid(context, old, dark, pal),
          const SizedBox(height: 22),
          _banner(context, AppStrings.t('new_testament_flat'), '27 ${AppStrings.t('books')}', Icons.auto_stories_rounded, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TestamentScreen(testament: 'new'))), pal),
          const SizedBox(height: 10),
          _bookGrid(context, neu, dark, pal),
        ],
      ),
    );
  }

  Widget _searchField(TextEditingController c, String hint, bool dark, AppPalette pal) {
    return TextField(
      controller: c,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(Icons.search, color: pal.button),
        filled: true,
        fillColor: dark ? pal.secondary : Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: pal.accent.withValues(alpha: 0.5))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: pal.accent.withValues(alpha: 0.5))),
      ),
    );
  }

  Widget _banner(BuildContext context, String title, String sub, IconData icon, VoidCallback onTap, AppPalette pal) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [pal.secondary, pal.primary]),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: pal.accent.withValues(alpha: 0.55)),
        ),
        child: Row(children: [
          Container(width: 46, height: 46, decoration: BoxDecoration(color: pal.accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: pal.accent)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'SerifBible')),
            const SizedBox(height: 2),
            Text(sub, style: const TextStyle(color: Color(0xDDE8DCC0), fontSize: 12)),
          ])),
          Icon(Icons.chevron_right, color: pal.accent),
        ]),
      ),
    );
  }

  Widget _bookGrid(BuildContext context, List<BookInfo> books, bool dark, AppPalette pal) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.6),
      itemCount: books.length,
      itemBuilder: (context, i) {
        final b = books[i];
        return InkWell(
          onTap: () => _openBook(context, b),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: dark ? pal.secondary : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: pal.accent.withValues(alpha: 0.45)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0,2))],
            ),
            child: Row(children: [
              Icon(b.isOld ? Icons.menu_book_rounded : Icons.auto_stories_rounded, color: pal.button, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(b.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: dark ? Colors.white : pal.text, fontWeight: FontWeight.w700, fontSize: 13)),
                Text('${b.chapters} ${AppStrings.t('chapters_count')}', style: TextStyle(color: dark ? Colors.white60 : Colors.black54, fontSize: 11)),
              ])),
            ]),
          ),
        );
      },
    );
  }

  void _openBook(BuildContext context, BookInfo b) {
    final pal = AppPalettes.current();
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: pal.primary, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))), builder: (ctx) {
      return DraggableScrollableSheet(expand: false, initialChildSize: 0.6, maxChildSize: 0.9, builder: (ctx, ctrl) {
        return Column(children: [
          const SizedBox(height: 10),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 12),
          Text(b.name, style: TextStyle(color: pal.accent, fontSize: 22, fontWeight: FontWeight.w800, fontFamily: 'SerifBible')),
          const SizedBox(height: 4),
          Text('${b.chapters} ${AppStrings.t('chapters_count')}', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          Expanded(child: GridView.builder(controller: ctrl, padding: const EdgeInsets.all(16), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 6, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1), itemCount: b.chapters, itemBuilder: (ctx, i) {
            final n = i + 1;
            return InkWell(onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => ReaderScreen(initialFolder: b.folder, initialChapter: n))); }, child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(color: pal.secondary, borderRadius: BorderRadius.circular(8), border: Border.all(color: pal.accent.withValues(alpha: 0.45))),
              child: Text('$n', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ));
          })),
        ]);
      });
    });
  }
}
