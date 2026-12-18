import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import 'reader_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final items = AppState.instance.history;
    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(
        title: Text(AppStrings.t('history'), style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'SerifBible')),
        actions: [
          if (items.isNotEmpty)
            IconButton(icon: const Icon(Icons.delete_sweep_outlined), tooltip: AppStrings.t('clear_history'), onPressed: () async {
              final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                title: Text(AppStrings.t('clear_history')),
                content: Text(AppStrings.t('clear_history_confirm')),
                actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.t('cancel'))), TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppStrings.t('delete')))],
              ));
              if (ok == true) { await AppState.instance.clearHistory(); setState(() {}); }
            })
        ],
      ),
      body: items.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.history, size: 64, color: pal.button.withValues(alpha: 0.6)),
              const SizedBox(height: 12),
              Text(AppStrings.t('no_history'), style: TextStyle(color: dark ? Colors.white70 : Colors.black54, fontSize: 16)),
            ]))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _)  => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final h = items[i];
                return Container(
                  decoration: BoxDecoration(color: dark ? const Color(0xFF162B4A) : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0x66C9A44A))),
                  child: ListTile(
                    leading: const Icon(Icons.history, color: AppColors.goldDark),
                    title: Text(h.ref, style: TextStyle(color: dark ? Colors.white : const Color(0xFF1F2E3D), fontWeight: FontWeight.w700)),
                    subtitle: Text(h.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: dark ? Colors.white60 : Colors.black54)),
                    trailing: Text(_fmtDate(h.visitedAt), style: TextStyle(color: dark ? Colors.white54 : Colors.black45, fontSize: 11)),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReaderScreen(initialFolder: h.bookFolder, initialChapter: h.chapter, initialVerse: h.verse))),
                  ),
                );
              },
            ),
    );
  }

  String _fmtDate(String iso) {
    try { final d = DateTime.parse(iso).toLocal(); return '${d.day}/${d.month} ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}'; } catch (_) { return ''; }
  }
}

