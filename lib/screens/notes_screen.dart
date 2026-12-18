import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

class NotesScreen extends StatefulWidget {
  final String? initialBookFolder;
  final String? initialBookName;
  final int? initialChapter;
  final int? initialVerse;
  final String? initialVerseText;
  const NotesScreen({super.key, this.initialBookFolder, this.initialBookName, this.initialChapter, this.initialVerse, this.initialVerseText});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _q = '';

  @override
  void initState() {
    super.initState();
    // If opened with verse context, prompt to create a note immediately.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialBookName != null) _openEditor();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final items = AppState.instance.notes.where((n) {
      final t = _q.toLowerCase();
      return t.isEmpty || n.title.toLowerCase().contains(t) || n.content.toLowerCase().contains(t) || n.ref.toLowerCase().contains(t);
    }).toList();
    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('notes'), style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'SerifBible'))),
      floatingActionButton: FloatingActionButton(backgroundColor: pal.accent, foregroundColor: pal.primary, onPressed: () => _openEditor(), child: const Icon(Icons.add)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: InputDecoration(hintText: AppStrings.t('search_notes'), prefixIcon: Icon(Icons.search, color: pal.button), filled: true, fillColor: dark ? pal.secondary : Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            onChanged: (v) => setState(() => _q = v),
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            Padding(padding: const EdgeInsets.only(top: 60), child: Column(children: [
              Icon(Icons.note_alt_outlined, size: 64, color: pal.button.withValues(alpha: 0.6)),
              const SizedBox(height: 12),
              Text(AppStrings.t('no_notes'), style: TextStyle(color: dark ? Colors.white70 : Colors.black54, fontSize: 16)),
              const SizedBox(height: 6),
              Text(AppStrings.t('notes_hint'), textAlign: TextAlign.center, style: TextStyle(color: dark ? Colors.white54 : Colors.black45)),
            ]))
          else
            ...items.map((n) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: dark ? pal.secondary : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: pal.accent.withValues(alpha: 0.45))),
              child: InkWell(
                onTap: () => _openEditor(existing: n),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(n.title.isEmpty ? AppStrings.t('untitled_note') : n.title, style: TextStyle(color: dark ? Colors.white : const Color(0xFF1F2E3D), fontSize: 17, fontWeight: FontWeight.w800))),
                    IconButton(onPressed: () async { await AppState.instance.deleteNote(n.id); setState(() {}); }, icon: const Icon(Icons.delete_outline, color: Colors.redAccent)),
                  ]),
                  if (n.ref.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(n.ref, style: TextStyle(color: pal.button, fontWeight: FontWeight.w700, fontSize: 12))),
                  Text(n.content, maxLines: 4, overflow: TextOverflow.ellipsis, style: TextStyle(color: dark ? const Color(0xFFEDE6D6) : const Color(0xFF3A352D), height: 1.45)),
                  const SizedBox(height: 8),
                  Text('${AppStrings.t('updated_at')}: ${_fmtDate(n.updatedAt)}', style: TextStyle(color: dark ? Colors.white54 : Colors.black45, fontSize: 11)),
                ]),
              ),
            )),
        ],
      ),
    );
  }

  Future<void> _openEditor({NoteItem? existing}) async {
    final titleC = TextEditingController(text: existing?.title ?? (widget.initialBookName != null && existing == null ? 'Nota sobre ${widget.initialBookName} ${widget.initialChapter}:${widget.initialVerse}' : ''));
    final contentC = TextEditingController(text: existing?.content ?? (widget.initialVerseText != null && existing == null ? '"${widget.initialVerseText}"\n\n' : ''));
    final ref = existing?.ref ?? (widget.initialBookName != null ? '${widget.initialBookName} ${widget.initialChapter}${widget.initialVerse != null ? ':${widget.initialVerse}' : ''}' : '');
    await showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: const Color(0xFF10294A), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))), builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 14),
          Text(existing == null ? AppStrings.t('new_note') : AppStrings.t('edit_note'), style: const TextStyle(color: AppColors.gold, fontSize: 20, fontWeight: FontWeight.w800, fontFamily: 'SerifBible')),
          if (ref.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(ref, style: const TextStyle(color: Color(0xFFD8CFAF)))),
          const SizedBox(height: 12),
          TextField(controller: titleC, style: const TextStyle(color: Colors.white), decoration: _dec(AppStrings.t('note_title'))),
          const SizedBox(height: 10),
          TextField(controller: contentC, style: const TextStyle(color: Colors.white), decoration: _dec(AppStrings.t('note_body_hint')), minLines: 5, maxLines: 10),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.t('cancel')))),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: const Color(0xFF2A1F0A)), onPressed: () async {
              final now = DateTime.now().toIso8601String();
              final note = NoteItem(
                id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
                title: titleC.text.trim(),
                content: contentC.text.trim(),
                bookFolder: existing?.bookFolder ?? widget.initialBookFolder,
                bookName: existing?.bookName ?? widget.initialBookName,
                chapter: existing?.chapter ?? widget.initialChapter,
                verse: existing?.verse ?? widget.initialVerse,
                createdAt: existing?.createdAt ?? now,
                updatedAt: now,
              );
              await AppState.instance.saveNote(note);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (mounted) setState(() {});
            }, child: Text(AppStrings.t('save')))),
          ]),
        ]),
      );
    });
  }

  InputDecoration _dec(String hint) => InputDecoration(hintText: hint, hintStyle: const TextStyle(color: Colors.white38), filled: true, fillColor: const Color(0xFF18345A), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0x55F2C65B))));

  String _fmtDate(String iso) { try { final d = DateTime.parse(iso); return '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}'; } catch (_) { return ''; } }
}

