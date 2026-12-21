import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/bible_service.dart';
import '../services/search_service.dart';
import '../theme/app_theme.dart';
import 'reader_screen.dart';

class TestamentScreen extends StatefulWidget {
  final String testament; // 'old' or 'new'
  const TestamentScreen({super.key, required this.testament});

  @override
  State<TestamentScreen> createState() => _TestamentScreenState();
}

class _TestamentScreenState extends State<TestamentScreen> {
  final _q = TextEditingController();
  List<BookInfo> _books = [];
  List<BookInfo> _filtered = [];
  bool _loading = true;

  bool get isOld => widget.testament == 'old';

  @override
  void initState() {
    super.initState();
    _load();
    _q.addListener(_apply);
  }

  Future<void> _load() async {
    final books = (await BibleService.instance.loadBooks()).where((b) => b.testament == widget.testament).toList();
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
    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(
        title: Column(children: [
          Text(isOld ? '39 ${AppStrings.t('books').toUpperCase()}' : '27 ${AppStrings.t('books').toUpperCase()}', style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: pal.accent.withValues(alpha: 0.85))),
          Text(isOld ? AppStrings.t('old_testament_flat') : AppStrings.t('new_testament_flat'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, fontFamily: 'SerifBible')),
        ]),
      ),
      body: _loading ? Center(child: CircularProgressIndicator(color: pal.accent)) : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            isOld
                ? 'La revelación de Dios, la creación, la ley y las promesas que prepararon el camino del Salvador.'
                : 'La vida de Jesucristo, el nacimiento de la iglesia y la esperanza de la redención.',
            style: TextStyle(color: dark ? const Color(0xFFD8CFAF) : const Color(0xFF5A4A2E), fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _q,
            decoration: InputDecoration(
              hintText: '${AppStrings.t('search')}...',
              prefixIcon: Icon(Icons.search, color: pal.button),
              filled: true,
              fillColor: dark ? pal.secondary : Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: pal.accent.withValues(alpha: 0.5))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: pal.accent.withValues(alpha: 0.5))),
            ),
          ),
          const SizedBox(height: 14),
          ..._filtered.map((b) => _bookTile(context, b, dark, pal)),
        ],
      ),
    );
  }

  Widget _bookTile(BuildContext context, BookInfo b, bool dark, AppPalette pal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: dark ? pal.secondary : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: pal.accent.withValues(alpha: 0.45)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(width: 42, height: 42, decoration: BoxDecoration(color: pal.accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10)), child: Icon(isOld ? Icons.menu_book_rounded : Icons.auto_stories_rounded, color: pal.button)),
        title: Text(b.name, style: TextStyle(color: dark ? Colors.white : pal.text, fontWeight: FontWeight.w700, fontSize: 16)),
        subtitle: Text('${b.chapters} ${AppStrings.t('chapters_count')}', style: TextStyle(color: dark ? Colors.white60 : Colors.black54)),
        trailing: Icon(Icons.chevron_right, color: pal.button),
        onTap: () => _openBook(context, b),
      ),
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
          Text(AppStrings.t('select_chapter'), style: const TextStyle(color: Colors.white70)),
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
