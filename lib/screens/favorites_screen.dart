import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../services/search_service.dart';
import '../theme/app_theme.dart';
import 'reader_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  String _q = '';

  void _promptOpenFavorite(FavoriteVerse f, AppPalette pal) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(f.ref, style: const TextStyle(fontFamily: 'SerifBible', fontWeight: FontWeight.w800)),
        content: Text(
          '“${f.text}”${f.note.isNotEmpty ? '\n\n${f.note}' : ''}',
          maxLines: 5,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.t('cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReaderScreen(
                    initialFolder: f.bookFolder,
                    initialChapter: f.chapter,
                    initialVerse: f.verse,
                  ),
                ),
              );
            },
            child: Text(AppStrings.t('open'), style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final items = AppState.instance.favorites.where((f) {
      final t = SearchService.normalize(_q.trim());
      return t.isEmpty ||
          SearchService.normalize(f.text).contains(t) ||
          SearchService.normalize(f.ref).contains(t) ||
          SearchService.normalize(f.bookName).contains(t) ||
          SearchService.normalize(f.note).contains(t) ||
          SearchService.normalize(f.collection).contains(t);
    }).toList();

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : const Color(0xFFF7F0DE),
      appBar: AppBar(
        title: Text(AppStrings.t('favorites'), style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'SerifBible')),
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: AppStrings.t('search_favorites'),
                prefixIcon: Icon(Icons.search, color: pal.button),
                filled: true,
                fillColor: dark ? pal.secondary : Colors.white.withValues(alpha: 0.94),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (v) => setState(() => _q = v),
            ),
            const SizedBox(height: 14),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Column(
                  children: [
                    Icon(Icons.favorite_border, size: 64, color: pal.button.withValues(alpha: 0.6)),
                    const SizedBox(height: 12),
                    Text(AppStrings.t('no_favorites'), style: TextStyle(color: dark ? Colors.white70 : Colors.black54, fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(AppStrings.t('favorites_hint'), textAlign: TextAlign.center, style: TextStyle(color: dark ? Colors.white54 : Colors.black45)),
                  ],
                ),
              )
            else
              ...items.map((f) => InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _promptOpenFavorite(f, pal),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: dark ? pal.secondary : Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: pal.accent.withValues(alpha: 0.6)),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.favorite, color: Color(0xFFD46A6A), size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  f.ref,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: pal.button, fontWeight: FontWeight.w800, fontSize: 15.5),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(_fmtDate(f.savedAt), style: TextStyle(color: dark ? Colors.white54 : Colors.black45, fontSize: 11)),
                            ],
                          ),
                          if (f.collection.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: pal.accent.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                f.collection,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: pal.button, fontSize: 11.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Text(
                            '"${f.text}"',
                            style: TextStyle(
                              color: dark ? const Color(0xFFEDE6D6) : const Color(0xFF2D2A24),
                              fontSize: 16,
                              height: 1.55,
                              fontFamily: 'SerifBible',
                            ),
                          ),
                          if (f.note.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: pal.accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                                border: Border(left: BorderSide(color: pal.accent, width: 3)),
                              ),
                              child: Text(
                                f.note,
                                style: TextStyle(color: dark ? Colors.white : const Color(0xFF2A241A), fontSize: 13, fontStyle: FontStyle.italic),
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Divider(height: 1, color: pal.accent.withValues(alpha: 0.3)),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _actionBtn(
                                Icons.menu_book_rounded,
                                AppStrings.t('open'),
                                dark ? pal.accent : pal.primary,
                                () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReaderScreen(initialFolder: f.bookFolder, initialChapter: f.chapter, initialVerse: f.verse))),
                              ),
                              _actionBtn(
                                Icons.copy_rounded,
                                AppStrings.t('copy'),
                                dark ? pal.accent : pal.primary,
                                () async {
                                  await Clipboard.setData(ClipboardData(text: '"${f.text}"\n— ${f.ref}'));
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.t('copied'))));
                                },
                              ),
                              _actionBtn(
                                Icons.share_rounded,
                                AppStrings.t('share'),
                                dark ? pal.accent : pal.primary,
                                () {
                                  final box = context.findRenderObject() as RenderBox?;
                                  final origin = box != null ? box.localToGlobal(Offset.zero) & box.size : null;
                                  Share.share('"${f.text}"\n— ${f.ref}', sharePositionOrigin: origin);
                                },
                              ),
                              _actionBtn(
                                Icons.delete_outline_rounded,
                                AppStrings.t('delete'),
                                Colors.redAccent,
                                () async {
                                  final ok = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: Text(AppStrings.t('delete')),
                                      content: Text(f.ref),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.t('cancel'))),
                                        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppStrings.t('delete'), style: const TextStyle(color: Colors.redAccent))),
                                      ],
                                    ),
                                  );
                                  if (ok == true) {
                                    await AppState.instance.removeFavorite(f.key);
                                    if (mounted) setState(() {});
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label, Color textColor, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: textColor),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: textColor)),
          ],
        ),
      ),
    );
  }

  String _fmtDate(String iso) {
    try {
      final d = DateTime.parse(iso);
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return '';
    }
  }
}
