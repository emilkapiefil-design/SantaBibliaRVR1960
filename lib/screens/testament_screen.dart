import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/bible_service.dart';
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
    final t = _q.text.trim().toLowerCase();
    setState(() {
      _filtered = t.isEmpty ? _books : _books.where((b) => b.name.toLowerCase().contains(t)).toList();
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
      body: _loading ? const Center(child: CircularProgressIndicator(color: AppColors.gold)) : ListView(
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
              hintText: isOld ? 'Buscar en el Antiguo Testamento...' : 'Buscar en el Nuevo Testamento...',
              prefixIcon: const Icon(Icons.search, color: AppColors.goldDark),
              filled: true,
              fillColor: dark ? const Color(0xFF162B4A) : Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFD8CFAF))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFD8CFAF))),
            ),
          ),
          const SizedBox(height: 14),
          ..._filtered.map((b) => _bookTile(context, b, dark)),
        ],
      ),
    );
  }

  Widget _bookTile(BuildContext context, BookInfo b, bool dark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF162B4A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x66C9A44A)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0x22C9A44A), borderRadius: BorderRadius.circular(10)), child: Icon(isOld ? Icons.menu_book_rounded : Icons.auto_stories_rounded, color: AppColors.goldDark)),
        title: Text(b.name, style: TextStyle(color: dark ? Colors.white : const Color(0xFF1F2E3D), fontWeight: FontWeight.w700, fontSize: 16)),
        subtitle: Text('${b.chapters} ${AppStrings.t('chapters_count')}', style: TextStyle(color: dark ? Colors.white60 : Colors.black54)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.goldDark),
        onTap: () => _openBook(context, b),
      ),
    );
  }

  void _openBook(BuildContext context, BookInfo b) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: const Color(0xFF10294A), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))), builder: (ctx) {
      return DraggableScrollableSheet(expand: false, initialChildSize: 0.6, maxChildSize: 0.9, builder: (ctx, ctrl) {
        return Column(children: [
          const SizedBox(height: 10),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 12),
          Text(b.name, style: const TextStyle(color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.w800, fontFamily: 'SerifBible')),
          const SizedBox(height: 4),
          Text(AppStrings.t('select_chapter'), style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          Expanded(child: GridView.builder(controller: ctrl, padding: const EdgeInsets.all(16), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 6, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1), itemCount: b.chapters, itemBuilder: (ctx, i) {
            final n = i + 1;
            return InkWell(onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => ReaderScreen(initialFolder: b.folder, initialChapter: n))); }, child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(color: const Color(0xFF1A3A63), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0x55F2C65B))),
              child: Text('$n', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ));
          })),
        ]);
      });
    });
  }
}
