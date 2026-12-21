import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../services/bible_service.dart';
import '../services/bible_versions_service.dart';
import '../theme/app_theme.dart';

class ShareVerseScreen extends StatefulWidget {
  final String? initialFolder;
  final int? initialChapter;
  final int? initialVerse;
  const ShareVerseScreen({super.key, this.initialFolder, this.initialChapter, this.initialVerse});
  @override
  State<ShareVerseScreen> createState() => _ShareVerseScreenState();
}

class _ShareVerseScreenState extends State<ShareVerseScreen> {
  BookInfo? _book;
  int _chapter = 1;
  int _verseFrom = 1;
  int _verseTo = 1;
  String _mode = 'verse'; // verse, range, chapter, ref
  String _cardTheme = 'navy_gold';
  String _text = '';
  int _maxVerse = 1;
  List<BookInfo> _books = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _books = await BibleService.instance.loadBooks();
    final p = AppState.instance.progress;
    final folder = widget.initialFolder ?? p.bookFolder;
    _book = _books.firstWhere((b) => b.folder == folder, orElse: () => _books.first);
    _chapter = widget.initialChapter ?? p.chapter;
    _verseFrom = widget.initialVerse ?? p.verse;
    _verseTo = _verseFrom;
    await _loadText();
  }

  Future<void> _loadText() async {
    setState(() => _loading = true);
    final b = _book;
    if (b == null) return;
    final data = await BibleService.instance.loadChapter(b.folder, _chapter.clamp(1, b.chapters));
    if (!mounted) return;
    _maxVerse = data.verses.isEmpty ? 1 : data.verses.length;
    _verseFrom = _verseFrom.clamp(1, _maxVerse);
    _verseTo = _verseTo.clamp(_verseFrom, _maxVerse);

    final code = BibleVersionsService.instance.byId(AppState.instance.bibleVersion).shortCode;
    String body;
    if (data.verses.isEmpty) {
      body = '';
    } else if (_mode == 'chapter') {
      body = data.verses.map((v) => '${v.number}. ${v.text}').join('\n');
    } else if (_mode == 'range') {
      body = data.verses.where((v) => v.number >= _verseFrom && v.number <= _verseTo).map((v) => '${v.number}. ${v.text}').join(' ');
    } else if (_mode == 'ref') {
      body = '${b.name} $_chapter:$_verseFrom ($code)';
    } else {
      final v = data.verses.firstWhere((x) => x.number == _verseFrom, orElse: () => data.verses.first);
      body = v.text;
    }

    setState(() {
      _text = body;
      _loading = false;
    });
  }

  String _referenceLabel() {
    if (_book == null) return '';
    final code = BibleVersionsService.instance.byId(AppState.instance.bibleVersion).shortCode;
    if (_mode == 'chapter') return '${_book!.name} $_chapter ($code)';
    if (_mode == 'range' && _verseTo > _verseFrom) return '${_book!.name} $_chapter:$_verseFrom-$_verseTo ($code)';
    return '${_book!.name} $_chapter:$_verseFrom ($code)';
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ref = _referenceLabel();
    final payload = _mode == 'ref' ? ref : '"$_text"\n\n— $ref';

    final cardColors = switch (_cardTheme) {
      'parchment' => [const Color(0xFFF7F0DE), const Color(0xFFE7D3A7)],
      'olive' => [const Color(0xFF253B28), const Color(0xFF152417)],
      'wine' => [const Color(0xFF5A1A2D), const Color(0xFF330C18)],
      _ => [const Color(0xFF123A6B), const Color(0xFF071D49)],
    };
    final isLightCard = _cardTheme == 'parchment';

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('share_word'), style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'SerifBible'))),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: pal.accent))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(value: 'verse', label: Text(AppStrings.t('verse_single'))),
                    ButtonSegment(value: 'range', label: Text(AppStrings.t('verse_range'))),
                    ButtonSegment(value: 'chapter', label: Text(AppStrings.t('chapter'))),
                    ButtonSegment(value: 'ref', label: Text(AppStrings.t('citation'))),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (v) async {
                    _mode = v.first;
                    await _loadText();
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: cardColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: pal.accent, width: 1.5),
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.menu_book_rounded, color: isLightCard ? pal.primary : pal.accent),
                        const SizedBox(width: 8),
                        Text(
                          '${AppStrings.t('app_title')} ${BibleVersionsService.instance.byId(AppState.instance.bibleVersion).shortCode}',
                          style: TextStyle(color: isLightCard ? pal.primary : pal.accent, fontWeight: FontWeight.w800),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      Text(
                        _mode == 'chapter' ? (_text.length > 450 ? '${_text.substring(0, 450)}...' : _text) : (_mode == 'ref' ? ref : '"$_text"'),
                        style: TextStyle(color: isLightCard ? const Color(0xFF231A0F) : Colors.white, fontSize: 17, height: 1.5, fontFamily: 'SerifBible'),
                      ),
                      const SizedBox(height: 12),
                      Text(ref, style: TextStyle(color: isLightCard ? pal.button : const Color(0xFFF2D98A), fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final entry in {
                      'navy_gold': AppStrings.t('card_navy_gold'),
                      'parchment': AppStrings.t('card_parchment'),
                      'olive': AppStrings.t('card_olive'),
                      'wine': AppStrings.t('card_wine'),
                    }.entries)
                      ChoiceChip(
                        label: Text(entry.value),
                        selected: _cardTheme == entry.key,
                        selectedColor: pal.accent,
                        onSelected: (_) => setState(() => _cardTheme = entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _book?.folder,
                  decoration: InputDecoration(labelText: AppStrings.t('book'), border: const OutlineInputBorder()),
                  items: _books.map((b) => DropdownMenuItem(value: b.folder, child: Text(b.name))).toList(),
                  onChanged: (v) async {
                    _book = _books.firstWhere((b) => b.folder == v);
                    _chapter = 1;
                    _verseFrom = 1;
                    _verseTo = 1;
                    await _loadText();
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: _chapter.clamp(1, _book?.chapters ?? 1),
                        decoration: InputDecoration(labelText: AppStrings.t('chapter'), border: const OutlineInputBorder()),
                        items: List.generate(_book?.chapters ?? 1, (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}'))),
                        onChanged: (v) async {
                          _chapter = v ?? 1;
                          _verseFrom = 1;
                          _verseTo = 1;
                          await _loadText();
                        },
                      ),
                    ),
                    if (_mode != 'chapter') ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: _verseFrom.clamp(1, _maxVerse),
                          decoration: InputDecoration(labelText: AppStrings.t('verse'), border: const OutlineInputBorder()),
                          items: List.generate(_maxVerse, (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}'))),
                          onChanged: (v) async {
                            _verseFrom = v ?? 1;
                            if (_verseTo < _verseFrom) _verseTo = _verseFrom;
                            await _loadText();
                          },
                        ),
                      ),
                    ],
                    if (_mode == 'range') ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: _verseTo.clamp(_verseFrom, _maxVerse),
                          decoration: InputDecoration(labelText: AppStrings.t('to_verse'), border: const OutlineInputBorder()),
                          items: List.generate(_maxVerse - _verseFrom + 1, (i) => DropdownMenuItem(value: _verseFrom + i, child: Text('${_verseFrom + i}'))),
                          onChanged: (v) async {
                            _verseTo = v ?? _verseFrom;
                            await _loadText();
                          },
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Builder(
                  builder: (btnCtx) => ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.all(14)),
                    onPressed: () {
                      final box = btnCtx.findRenderObject() as RenderBox?;
                      final origin = box != null ? box.localToGlobal(Offset.zero) & box.size : null;
                      Share.share(payload, sharePositionOrigin: origin);
                    },
                    icon: const Icon(Icons.share_rounded),
                    label: Text(AppStrings.t('share'), style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: payload));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.t('copied'))));
                    }
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: Text(AppStrings.t('copy')),
                ),
              ],
            ),
    );
  }
}
