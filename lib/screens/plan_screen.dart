import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../services/bible_service.dart';
import '../theme/app_theme.dart';
import 'reader_screen.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});
  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  late Future<List<BookInfo>> _booksFuture;
  String _plan = 'gospels30';

  @override
  void initState() {
    super.initState();
    _booksFuture = BibleService.instance.loadBooks();
  }

  List<_PlanItem> _buildPlan(List<BookInfo> books, String planId) {
    BookInfo? by(String f) {
      for (final b in books) {
        if (b.folder == f) return b;
      }
      return null;
    }
    final List<_PlanItem> items = [];
    void add(String folder, int from, int to) {
      final b = by(folder); if (b == null) return;
      for (int c = from; c <= to && c <= b.chapters; c++) {
        items.add(_PlanItem(book: b, chapter: c, label: '${b.name} $c'));
      }
    }
    if (planId == 'gospels30') {
      add('mateo', 1, 10);
      add('marcos', 1, 6);
      add('lucas', 1, 8);
      add('juan', 1, 6);
    } else if (planId == 'psalms30') {
      add('salmos', 1, 30);
    } else if (planId == 'nt90') {
      // Representative NT plan: first chapters across NT (90 readings)
      for (final f in ['mateo','marcos','lucas','juan','hechos','romanos','1-corintios','2-corintios','galatas','efesios','filipenses','colosenses','1-tesalonicenses','2-tesalonicenses','1-timoteo','2-timoteo','tito','filemon','hebreos','santiago','1-pedro','2-pedro','1-juan','2-juan','3-juan','judas','apocalipsis']) {
        final b = by(f); if (b == null) continue;
        final take = f == 'mateo' ? 10 : f == 'lucas' ? 8 : f == 'hechos' ? 8 : f == 'romanos' ? 6 : f == 'hebreos' ? 6 : f == 'apocalipsis' ? 6 : 2;
        add(f, 1, take > b.chapters ? b.chapters : take);
        if (items.length >= 90) break;
      }
      if (items.length > 90) return items.sublist(0, 90);
    } else {
      // Genesis starter
      add('genesis', 1, 30);
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('reading_plan'), style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'SerifBible'))),
      body: FutureBuilder<List<BookInfo>>(
        future: _booksFuture,
        builder: (context, snap) {
          if (!snap.hasData) return Center(child: CircularProgressIndicator(color: pal.accent));
          final items = _buildPlan(snap.data!, _plan);
          final done = items.where((it) => AppState.instance.planDone[it.key(_plan)] == true).length;
          final pct = items.isEmpty ? 0.0 : done / items.length;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _planSelector(dark, pal),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [pal.secondary, pal.primary]),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: pal.accent.withValues(alpha: 0.6)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(AppStrings.t('progress'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: pct, minHeight: 10, backgroundColor: Colors.white24, color: pal.accent, borderRadius: BorderRadius.circular(8)),
                  const SizedBox(height: 8),
                  Text('$done / ${items.length} ${AppStrings.t('readings_completed')} · ${(pct * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Color(0xFFEDE6D6))),
                ]),
              ),
              const SizedBox(height: 14),
              ...items.asMap().entries.map((e) => _tile(e.value, e.key, dark, pal)),
            ],
          );
        },
      ),
    );
  }

  Widget _planSelector(bool dark, AppPalette pal) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: dark ? pal.secondary : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: pal.accent.withValues(alpha: 0.45))),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _plan,
          isExpanded: true,
          items: const [
            DropdownMenuItem(value: 'gospels30', child: Text('Evangelios (30 lecturas)')),
            DropdownMenuItem(value: 'psalms30', child: Text('Salmos seleccionados (30 lecturas)')),
            DropdownMenuItem(value: 'genesis30', child: Text('Génesis (30 lecturas)')),
            DropdownMenuItem(value: 'nt90', child: Text('Nuevo Testamento (90 lecturas)')),
          ],
          onChanged: (v) => setState(() => _plan = v ?? _plan),
        ),
      ),
    );
  }

  Widget _tile(_PlanItem item, int index, bool dark, AppPalette pal) {
    final key = item.key(_plan);
    final checked = AppState.instance.planDone[key] == true;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: dark ? pal.secondary : Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: pal.accent.withValues(alpha: 0.35))),
      child: ListTile(
        leading: Checkbox(value: checked, activeColor: pal.accent, onChanged: (v) async { await AppState.instance.setPlanDone(key, v ?? false); if (mounted) setState(() {}); }),
        title: Text('${AppStrings.t('day')} ${index + 1}: ${item.label}', style: TextStyle(color: dark ? Colors.white : pal.text, fontWeight: FontWeight.w600)),
        trailing: Icon(Icons.chevron_right, color: pal.button),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReaderScreen(initialFolder: item.book.folder, initialChapter: item.chapter))),
      ),
    );
  }
}

class _PlanItem {
  final BookInfo book;
  final int chapter;
  final String label;
  _PlanItem({required this.book, required this.chapter, required this.label});
  String key(String planId) => '$planId|${book.folder}|$chapter';
}
