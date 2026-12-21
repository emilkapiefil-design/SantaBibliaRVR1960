import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/bible_models.dart';
import '../services/bible_service.dart';
import '../services/bible_versions_service.dart';
import '../services/app_state.dart';
import '../services/tts_service.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import 'library_screen.dart';
import 'history_screen.dart';
import 'notes_screen.dart';
import 'search_screen.dart';
import 'share_screen.dart';
import 'appearance_screen.dart';
import 'voice_settings_screen.dart';

class ReaderScreen extends StatefulWidget {
  final String initialFolder;
  final int initialChapter;
  final int initialVerse;
  const ReaderScreen({
    super.key,
    required this.initialFolder,
    required this.initialChapter,
    this.initialVerse = 1,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> with WidgetsBindingObserver {
  final BibleService _bible = BibleService.instance;
  final TtsService _tts = TtsService.instance;
  final ScrollController _scroll = ScrollController();
  final ScrollController _chapScroll = ScrollController();
  final Map<int, GlobalKey> _verseKeys = {};

  List<BookInfo> _books = [];
  BookInfo? _book;
  int _chapter = 1;
  ChapterData? _data;
  int _selectedVerse = 1;
  bool _loading = true;
  String? _error;
  bool _fullscreen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _chapter = widget.initialChapter;
    _selectedVerse = widget.initialVerse;
    AppState.instance.addListener(_onState);
    _tts.addListener(_onTtsUpdate);
    _tts.onChapterChanged = _handleTtsChapterChanged;
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AppState.instance.removeListener(_onState);
    _tts.removeListener(_onTtsUpdate);
    if (_tts.onChapterChanged == _handleTtsChapterChanged) {
      _tts.onChapterChanged = null;
    }
    _scroll.dispose();
    _chapScroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && !AppState.instance.backgroundAudio && _tts.isSpeaking) {
      _tts.pause();
    }
  }

  void _onState() {
    if (mounted) setState(() {});
  }

  void _onTtsUpdate() {
    if (!mounted) return;
    if (_tts.isSpeaking && _tts.currentBookFolder == _book?.folder && _tts.currentChapter == _chapter) {
      final v = _tts.currentVerseNumber;
      if (_selectedVerse != v) {
        _selectedVerse = v;
        if (AppState.instance.autoScroll) {
          _scrollToVerse(v);
        }
      }
    }
    setState(() {});
  }

  Future<void> _handleTtsChapterChanged() async {
    if (!mounted) return;
    final folder = _tts.currentBookFolder;
    final ch = _tts.currentChapter;
    if (folder != null) {
      _book = _books.firstWhere((b) => b.folder == folder, orElse: () => _books.first);
      _chapter = ch;
      _selectedVerse = 1;
      await _loadChapter();
    }
  }

  Future<void> _init() async {
    _books = await _bible.loadBooks();
    _book = _books.firstWhere((b) => b.folder == widget.initialFolder, orElse: () => _books.first);
    _chapter = widget.initialChapter.clamp(1, _book!.chapters);
    await _loadChapter();
    await _tts.init();
    if (_selectedVerse > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToVerse(_selectedVerse));
    }
  }

  Future<void> _loadChapter() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _bible.loadChapter(_book!.folder, _chapter);
      _verseKeys.clear();
      for (final v in data.verses) {
        _verseKeys[v.number] = GlobalKey();
      }
      setState(() {
        _data = data;
        _loading = false;
        if (_selectedVerse < 1 || _selectedVerse > data.verses.length) _selectedVerse = 1;
      });
      _saveProgress();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scrollChapterTabIntoView();
        if (_selectedVerse > 1) {
          _scrollToVerse(_selectedVerse);
        } else if (_scroll.hasClients) {
          _scroll.jumpTo(0);
        }
      });
    } catch (e) {
      setState(() {
        _error = 'No se pudo cargar el capítulo. $e';
        _loading = false;
      });
    }
  }

  void _scrollChapterTabIntoView() {
    if (!_chapScroll.hasClients) return;
    final target = ((_chapter - 1) * 102.0 - 80).clamp(0.0, _chapScroll.position.maxScrollExtent);
    _chapScroll.animateTo(target, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  void _scrollToVerse(int verseNum) {
    final key = _verseKeys[verseNum];
    if (key?.currentContext != null) {
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        alignment: 0.25,
      );
    }
  }

  void _saveProgress() {
    final d = _data;
    if (d == null || d.verses.isEmpty) return;
    final v = d.verses.firstWhere((x) => x.number == _selectedVerse, orElse: () => d.verses.first);
    final p = ReadingProgress(
      bookFolder: d.bookFolder,
      bookName: d.bookName,
      chapter: d.chapter,
      verse: v.number,
      text: v.text,
      updatedAt: DateTime.now().toIso8601String(),
    );
    AppState.instance.saveProgress(p);
    AppState.instance.addHistory(HistoryEntry(
      bookFolder: d.bookFolder,
      bookName: d.bookName,
      chapter: d.chapter,
      verse: v.number,
      text: v.text,
      visitedAt: DateTime.now().toIso8601String(),
    ));
  }

  void _selectVerse(Verse v) {
    setState(() => _selectedVerse = v.number);
    _saveProgress();
  }

  void _goChapter(int c) {
    if (_book == null) return;
    if (c < 1 || c > _book!.chapters) return;
    if (_tts.isSpeaking) _tts.stop();
    setState(() {
      _chapter = c;
      _selectedVerse = 1;
    });
    _loadChapter();
  }

  Future<void> _toggleAudio() async {
    final d = _data;
    if (d == null) return;
    if (_tts.isSpeaking) {
      await _tts.pause();
    } else if (_tts.isPaused && _tts.currentBookFolder == d.bookFolder && _tts.currentChapter == d.chapter) {
      await _tts.resume();
    } else {
      await _tts.speakChapter(
        bookFolder: d.bookFolder,
        bookName: d.bookName,
        chapter: d.chapter,
        verses: d.verses,
        startFromVerse: AppState.instance.resumeLastPosition ? _selectedVerse : 1,
      );
      if (!_tts.isAvailable && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se detectó un motor TTS disponible en este dispositivo.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    final pal = AppPalettes.current();
    final tex = ReaderTextures.byId(s.readerTexture);
    final isDarkTex = tex.isDark || (s.themeMode == 'dark' && s.readerTexture == 'clean');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
      backgroundColor: tex.fallbackColor,
      body: Column(
        children: [
          if (!_fullscreen) _buildTopBar(pal),
          if (!_fullscreen) _buildChapterBar(pal),
          Expanded(
            child: Stack(
              children: [
                // Real texture background
                Positioned.fill(
                  child: tex.assetPath != null
                      ? Image.asset(tex.assetPath!, fit: BoxFit.cover)
                      : Container(color: isDarkTex ? const Color(0xFF0A172E) : tex.fallbackColor),
                ),
                if (isDarkTex && tex.assetPath != null)
                  Positioned.fill(
                    child: Container(color: Colors.black.withValues(alpha: 0.72)),
                  ),
                _loading
                    ? Center(child: CircularProgressIndicator(color: pal.accent))
                    : _error != null
                        ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
                        : _buildReadingContent(pal, tex, isDarkTex),
                if (_fullscreen)
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 8,
                    right: 12,
                    child: FloatingActionButton.small(
                      backgroundColor: pal.primary.withValues(alpha: 0.85),
                      foregroundColor: pal.accent,
                      onPressed: () {
                        setState(() => _fullscreen = false);
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!mounted) return;
                          _scrollChapterTabIntoView();
                          _scrollToVerse(_selectedVerse);
                        });
                      },
                      child: const Icon(Icons.fullscreen_exit_rounded),
                    ),
                  ),
              ],
            ),
          ),
          if (!_fullscreen) _buildIntegratedBottomDock(pal),
        ],
      ),
      ),
    );
  }

  Widget _buildTopBar(AppPalette pal) {
    final topPad = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.fromLTRB(6, topPad + 4, 6, 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [pal.primary, pal.secondary, pal.primary],
        ),
        border: Border(bottom: BorderSide(color: pal.accent.withValues(alpha: 0.55), width: 1)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: AppStrings.t('previous'),
            icon: Icon(Icons.arrow_back_rounded, color: pal.accent, size: 28),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: InkWell(
              onTap: _openChapterPicker,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    _book?.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'SerifBible',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${AppStrings.t('chapter')} $_chapter',
                    style: TextStyle(
                      color: AppColors.cream.withValues(alpha: 0.9),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: AppStrings.t('history'),
            icon: Icon(Icons.history_rounded, color: pal.accent, size: 24),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
          ),
          IconButton(
            tooltip: AppStrings.t('nav_library'),
            icon: Icon(Icons.menu_book_rounded, color: pal.accent, size: 24),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen()));
              if (mounted) setState(() {});
            },
          ),
          IconButton(
            tooltip: AppStrings.t('search'),
            icon: Icon(Icons.search_rounded, color: pal.accent, size: 25),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
        ],
      ),
    );
  }

  Widget _buildChapterBar(AppPalette pal) {
    final total = _book?.chapters ?? 1;
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.cream,
        border: Border(bottom: BorderSide(color: pal.accent.withValues(alpha: 0.45), width: 1)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 44),
            icon: Icon(Icons.chevron_left_rounded, color: pal.primary, size: 26),
            onPressed: _chapter > 1 ? () => _goChapter(_chapter - 1) : null,
          ),
          Expanded(
            child: ListView.builder(
              controller: _chapScroll,
              scrollDirection: Axis.horizontal,
              itemCount: total,
              itemBuilder: (context, idx) {
                final ch = idx + 1;
                final selected = ch == _chapter;
                return InkWell(
                  onTap: () => _goChapter(ch),
                  child: Container(
                    width: 102,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: selected ? pal.accent : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                    child: Text(
                      '${AppStrings.t('chapter_upper')} $ch',
                      style: TextStyle(
                        color: selected ? pal.primary : const Color(0xFF6B5D4A),
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                        fontSize: 12.5,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 44),
            icon: Icon(Icons.chevron_right_rounded, color: pal.primary, size: 26),
            onPressed: _chapter < total ? () => _goChapter(_chapter + 1) : null,
          ),
        ],
      ),
    );
  }

  Widget _buildReadingContent(AppPalette pal, ReaderTextureInfo tex, bool isDarkTex) {
    final d = _data!;
    final s = AppState.instance;
    final textColor = isDarkTex ? const Color(0xFFEDE6D6) : tex.textColor;

    return SingleChildScrollView(
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(s.sideMargin, 18, s.sideMargin, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Column(
              children: [
                _ornamentalDivider(pal),
                const SizedBox(height: 8),
                Text(
                  d.bookName.toUpperCase(),
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.85),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                    fontFamily: s.fontFamily,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${d.bookName} ${d.chapter}',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    fontFamily: s.fontFamily,
                  ),
                ),
                const SizedBox(height: 8),
                _ornamentalDivider(pal),
              ],
            ),
          ),
          SizedBox(height: s.paragraphSpacing + 8),
          for (final v in d.verses) _buildVerseItem(v, pal, s, textColor, isDarkTex),
        ],
      ),
    );
  }

  Widget _ornamentalDivider(AppPalette pal) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            height: 1.2,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.transparent, pal.button]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Icon(Icons.diamond_rounded, color: pal.button, size: 14),
        ),
        Expanded(
          child: Container(
            height: 1.2,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [pal.button, Colors.transparent]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVerseItem(
    Verse v,
    AppPalette pal,
    AppState s,
    Color textColor,
    bool isDarkTex,
  ) {
    final isSelected = v.number == _selectedVerse;
    final isSpeakingThis = _tts.isSpeaking &&
        _tts.currentBookFolder == _data?.bookFolder &&
        _tts.currentChapter == _chapter &&
        _tts.currentVerseNumber == v.number;

    final highlightBg = isSpeakingThis
        ? pal.accent.withValues(alpha: isDarkTex ? 0.25 : 0.38)
        : (isSelected ? pal.highlight : Colors.transparent);

    final hasStudy = v.study != null && v.study!.trim().isNotEmpty;

    return GestureDetector(
      key: _verseKeys[v.number],
      onTap: () => _selectVerse(v),
      onLongPress: () => _openVerseActions(v),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasStudy)
            Padding(
              padding: EdgeInsets.only(top: v.number == 1 ? 2 : 12, bottom: 8, left: 4, right: 4),
              child: Text(
                v.study!.trim(),
                style: TextStyle(
                  fontFamily: s.fontFamily,
                  fontSize: (s.fontSize * 0.92).clamp(14.0, 24.0),
                  fontWeight: FontWeight.w800,
                  fontStyle: FontStyle.italic,
                  color: isDarkTex ? pal.accent : pal.button,
                  height: 1.3,
                ),
              ),
            ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: EdgeInsets.only(bottom: s.verseSpacing),
            padding: EdgeInsets.symmetric(
              horizontal: isSelected || isSpeakingThis ? 12 : 4,
              vertical: isSelected || isSpeakingThis ? 10 : 4,
            ),
            decoration: BoxDecoration(
              color: highlightBg,
              borderRadius: BorderRadius.circular(10),
              border: (isSelected || isSpeakingThis)
                  ? Border(left: BorderSide(color: pal.accent, width: 3.5))
                  : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (s.showVerseNumbers) ...[
                  _buildVerseNumber(v.number, pal, s, textColor),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: isSpeakingThis && _tts.wordEnd > _tts.wordStart && _tts.wordEnd <= v.text.length
                      ? _buildHighlightedWordText(v.text, s, textColor, pal)
                      : Text(
                          v.text,
                          style: TextStyle(
                            fontFamily: s.fontFamily,
                            fontSize: s.fontSize,
                            height: s.lineHeight,
                            color: textColor,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerseNumber(int num, AppPalette pal, AppState s, Color textColor) {
    if (s.verseNumStyle == 'badge') {
      return Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: pal.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: pal.button.withValues(alpha: 0.5)),
        ),
        child: Text(
          '$num',
          style: TextStyle(
            fontSize: (s.fontSize * 0.65).clamp(11.0, 18.0),
            fontWeight: FontWeight.w800,
            color: pal.button,
          ),
        ),
      );
    }
    if (s.verseNumStyle == 'superscript') {
      return Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          '$num',
          style: TextStyle(
            fontFamily: s.fontFamily,
            fontSize: (s.fontSize * 0.65).clamp(11.0, 17.0),
            fontWeight: FontWeight.w700,
            color: pal.button,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text(
        '$num',
        style: TextStyle(
          fontFamily: s.fontFamily,
          fontSize: (s.fontSize * 0.85).clamp(13.0, 22.0),
          fontWeight: FontWeight.w600,
          color: textColor.withValues(alpha: 0.72),
        ),
      ),
    );
  }

  Widget _buildHighlightedWordText(String text, AppState s, Color textColor, AppPalette pal) {
    final start = _tts.wordStart.clamp(0, text.length);
    final end = _tts.wordEnd.clamp(start, text.length);
    final baseStyle = TextStyle(
      fontFamily: s.fontFamily,
      fontSize: s.fontSize,
      height: s.lineHeight,
      color: textColor,
    );
    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: [
          if (start > 0) TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: text.substring(start, end),
            style: baseStyle.copyWith(
              backgroundColor: pal.accent.withValues(alpha: 0.65),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF071D49),
            ),
          ),
          if (end < text.length) TextSpan(text: text.substring(end)),
        ],
      ),
    );
  }

  Widget _buildIntegratedBottomDock(AppPalette pal) {
    final s = AppState.instance;
    return Container(
      decoration: BoxDecoration(
        color: pal.primary,
        border: Border(top: BorderSide(color: pal.accent, width: 1.5)),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, -2))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Upper unified pill bar: Capítulos | Letra | Audio | Pantalla
              Container(
                height: 54,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [pal.secondary, pal.primary],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: pal.accent, width: 1.2),
                ),
                child: Row(
                  children: [
                    _dockAction(Icons.format_list_bulleted_rounded, AppStrings.t('chapters'), _openChapterPicker, pal),
                    _dockDivider(pal),
                    _dockAction(Icons.text_fields_rounded, AppStrings.t('font'), _openQuickFontSheet, pal, textIcon: 'Aa'),
                    _dockDivider(pal),
                    _dockAction(
                      _tts.isSpeaking ? Icons.pause_rounded : Icons.headphones_rounded,
                      AppStrings.t('audio'),
                      _toggleAudio,
                      pal,
                      active: _tts.isSpeaking,
                    ),
                    _dockDivider(pal),
                    _dockAction(
                      Icons.open_in_full_rounded,
                      AppStrings.t('screen'),
                      () {
                        setState(() => _fullscreen = true);
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) _scrollToVerse(_selectedVerse);
                        });
                      },
                      pal,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              // Lower integrated info bar: [Book icon] LEYENDO: Génesis 1:1 [Gear icon]
              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: pal.secondary.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: pal.accent.withValues(alpha: 0.75), width: 1),
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen())),
                      child: Icon(Icons.menu_book_rounded, color: pal.accent, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${AppStrings.t('reading_prefix')} ${_book?.name ?? ''} $_chapter:$_selectedVerse',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: s.readerTexture == 'dark' ? Colors.white : AppColors.cream,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: _openReaderSettingsMenu,
                      child: Icon(Icons.settings_rounded, color: pal.accent, size: 22),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dockDivider(AppPalette pal) => Container(width: 1, height: 34, color: pal.accent.withValues(alpha: 0.45));

  Widget _dockAction(IconData icon, String label, VoidCallback onTap, AppPalette pal, {String? textIcon, bool active = false}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (textIcon != null)
              Text(
                textIcon,
                style: TextStyle(
                  color: active ? Colors.white : pal.accent,
                  fontFamily: 'SerifBible',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                ),
              )
            else
              Icon(icon, color: active ? Colors.white : pal.accent, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: active ? pal.accent : Colors.white.withValues(alpha: 0.92),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openChapterPicker() {
    final total = _book?.chapters ?? 1;
    final pal = AppPalettes.current();
    showModalBottomSheet(
      context: context,
      backgroundColor: pal.primary,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${_book?.name ?? ''} — ${AppStrings.t('chapters')}', style: TextStyle(color: pal.accent, fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'SerifBible')),
            const SizedBox(height: 12),
            SizedBox(
              height: 260,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 6, crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemCount: total,
                itemBuilder: (_, i) {
                  final ch = i + 1;
                  final sel = ch == _chapter;
                  return InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      _goChapter(ch);
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: sel ? pal.accent : pal.secondary,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: pal.accent.withValues(alpha: 0.5)),
                      ),
                      child: Text('$ch', style: TextStyle(color: sel ? pal.primary : Colors.white, fontWeight: FontWeight.w700)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openQuickFontSheet() {
    final pal = AppPalettes.current();
    showModalBottomSheet(
      context: context,
      backgroundColor: pal.primary,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final s = AppState.instance;
          return Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${AppStrings.t('font_size')}: ${s.fontSize.round()}', style: TextStyle(color: pal.accent, fontWeight: FontWeight.w700)),
                Slider(
                  value: s.fontSize,
                  min: 14,
                  max: 34,
                  divisions: 10,
                  activeColor: pal.accent,
                  onChanged: (v) async {
                    await s.setFontSize(v);
                    setModalState(() {});
                  },
                ),
                Text('${AppStrings.t('line_height')}: ${s.lineHeight.toStringAsFixed(2)}', style: TextStyle(color: pal.accent, fontWeight: FontWeight.w700)),
                Slider(
                  value: s.lineHeight,
                  min: 1.2,
                  max: 2.1,
                  divisions: 9,
                  activeColor: pal.accent,
                  onChanged: (v) async {
                    await s.setLineHeight(v);
                    setModalState(() {});
                  },
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: ReaderTextures.all.map((t) {
                    final sel = s.readerTexture == t.id;
                    return ChoiceChip(
                      label: Text(t.label, style: TextStyle(color: sel ? pal.primary : Colors.white, fontSize: 12)),
                      selected: sel,
                      selectedColor: pal.accent,
                      backgroundColor: pal.secondary,
                      onSelected: (_) async {
                        await s.setReaderTexture(t.id);
                        setModalState(() {});
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AppearanceScreen()));
                    },
                    icon: Icon(Icons.palette_rounded, color: pal.accent),
                    label: Text(AppStrings.t('customize_appearance'), style: TextStyle(color: pal.accent)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openReaderSettingsMenu() {
    final pal = AppPalettes.current();
    showModalBottomSheet(
      context: context,
      backgroundColor: pal.primary,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.palette_rounded, color: pal.accent),
              title: Text(AppStrings.t('customize_appearance'), style: const TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AppearanceScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.record_voice_over_rounded, color: pal.accent),
              title: Text(AppStrings.t('voice_audio_settings'), style: const TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceSettingsScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openVerseActions(Verse v) {
    final d = _data;
    if (d == null) return;
    final pal = AppPalettes.current();
    final fav = AppState.instance.isFavorite(d.bookFolder, d.chapter, v.number);
    showModalBottomSheet(
      context: context,
      backgroundColor: pal.primary,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text('${d.bookName} ${d.chapter}:${v.number}', style: TextStyle(color: pal.accent, fontWeight: FontWeight.w800, fontSize: 16)),
            ),
            ListTile(
              leading: Icon(fav ? Icons.star_rounded : Icons.star_border_rounded, color: pal.accent),
              title: Text(fav ? AppStrings.t('remove_favorite') : AppStrings.t('add_favorite'), style: const TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(ctx);
                if (fav) {
                  await AppState.instance.toggleFavorite(FavoriteVerse(
                    bookFolder: d.bookFolder,
                    bookName: d.bookName,
                    chapter: d.chapter,
                    verse: v.number,
                    text: v.text,
                    savedAt: DateTime.now().toIso8601String(),
                  ));
                } else {
                  _openFavoriteOptions(d, v);
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.edit_note_rounded, color: pal.accent),
              title: Text(AppStrings.t('notes'), style: const TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => NotesScreen(initialBookFolder: d.bookFolder, initialBookName: d.bookName, initialChapter: d.chapter, initialVerse: v.number)));
              },
            ),
            ListTile(
              leading: Icon(Icons.headphones_rounded, color: pal.accent),
              title: Text(AppStrings.t('read_from_verse'), style: const TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                setState(() {
                  _selectedVerse = v.number;
                });
                _tts.speakChapter(
                  bookFolder: d.bookFolder,
                  bookName: d.bookName,
                  chapter: d.chapter,
                  verses: d.verses,
                  startFromVerse: v.number,
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.share_rounded, color: pal.accent),
              title: Text(AppStrings.t('share_word'), style: const TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => ShareVerseScreen(initialFolder: d.bookFolder, initialChapter: d.chapter, initialVerse: v.number)));
              },
            ),
            ListTile(
              leading: Icon(Icons.copy_rounded, color: pal.accent),
              title: Text(AppStrings.t('copy'), style: const TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(ctx);
                final code = BibleVersionsService.instance.byId(AppState.instance.bibleVersion).shortCode;
                await Clipboard.setData(ClipboardData(text: '"${v.text}"\n— ${d.bookName} ${d.chapter}:${v.number} ($code)'));
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.t('copied'))));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openFavoriteOptions(ChapterData d, Verse v) {
    final pal = AppPalettes.current();
    showModalBottomSheet(
      context: context,
      backgroundColor: pal.primary,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                '${AppStrings.t('favorites')} — ${d.bookName} ${d.chapter}:${v.number}',
                style: TextStyle(color: pal.accent, fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
            ListTile(
              leading: Icon(Icons.add_circle_outline_rounded, color: pal.accent),
              title: Text(AppStrings.t('create_new'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              subtitle: Text(AppStrings.t('create_new_sub'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                _openFavoriteEditor(d, v, isNew: true);
              },
            ),
            ListTile(
              leading: Icon(Icons.bookmarks_rounded, color: pal.accent),
              title: Text(AppStrings.t('add_to_other'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              subtitle: Text('${AppStrings.t('add_to_other_sub')} (${AppState.instance.favorites.length})', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                _openExistingFavoritesPicker(d, v);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _openFavoriteEditor(ChapterData d, Verse v, {required bool isNew, String initialCollection = ''}) {
    final pal = AppPalettes.current();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: pal.primary,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _FavoriteEditorSheet(
        chapterData: d,
        verse: v,
        isNew: isNew,
        initialCollection: initialCollection,
        palette: pal,
        onSaved: () {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${AppStrings.t('saved_in_favorites')}: ${d.bookName} ${d.chapter}:${v.number}')),
            );
          }
        },
      ),
    );
  }

  void _openExistingFavoritesPicker(ChapterData d, Verse v) {
    final pal = AppPalettes.current();
    final existing = AppState.instance.favorites;
    showModalBottomSheet(
      context: context,
      backgroundColor: pal.primary,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppStrings.t('saved_favorites_title'), style: TextStyle(color: pal.accent, fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'SerifBible')),
              const SizedBox(height: 8),
              if (existing.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(AppStrings.t('no_saved_favorites_yet'), style: const TextStyle(color: Colors.white70)),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: existing.length,
                    itemBuilder: (_, i) {
                      final f = existing[i];
                      final label = f.collection.isNotEmpty ? f.collection : f.ref;
                      return Card(
                        color: pal.secondary,
                        child: ListTile(
                          leading: Icon(Icons.star_rounded, color: pal.accent),
                          title: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            f.note.isNotEmpty ? '${f.ref} • ${f.note}' : f.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          onTap: () {
                            Navigator.pop(ctx);
                            _openFavoriteEditor(d, v, isNew: false, initialCollection: label);
                          },
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: BorderSide(color: pal.accent.withValues(alpha: 0.6))),
                onPressed: () => Navigator.pop(ctx),
                child: Text(AppStrings.t('cancel')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavoriteEditorSheet extends StatefulWidget {
  final ChapterData chapterData;
  final Verse verse;
  final bool isNew;
  final String initialCollection;
  final AppPalette palette;
  final VoidCallback onSaved;

  const _FavoriteEditorSheet({
    required this.chapterData,
    required this.verse,
    required this.isNew,
    required this.initialCollection,
    required this.palette,
    required this.onSaved,
  });

  @override
  State<_FavoriteEditorSheet> createState() => _FavoriteEditorSheetState();
}

class _FavoriteEditorSheetState extends State<_FavoriteEditorSheet> {
  late final TextEditingController _noteCtrl;
  late final TextEditingController _colCtrl;

  @override
  void initState() {
    super.initState();
    _noteCtrl = TextEditingController();
    _colCtrl = TextEditingController(text: widget.initialCollection);
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    _colCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.chapterData;
    final v = widget.verse;
    final pal = widget.palette;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.isNew ? AppStrings.t('create_new_favorite') : '${AppStrings.t('add_to_group')} "${widget.initialCollection}"',
              style: TextStyle(color: pal.accent, fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'SerifBible'),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: pal.secondary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: pal.accent.withValues(alpha: 0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${d.bookName} ${d.chapter}:${v.number}', style: TextStyle(color: pal.accent, fontWeight: FontWeight.w800, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text('“${v.text}”', maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontFamily: 'SerifBible', height: 1.4)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (widget.isNew) ...[
              TextField(
                controller: _colCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: AppStrings.t('group_label'),
                  labelStyle: const TextStyle(color: Colors.white70),
                  hintText: AppStrings.t('group_hint'),
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: pal.secondary,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _noteCtrl,
              style: const TextStyle(color: Colors.white),
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: AppStrings.t('note_optional'),
                labelStyle: const TextStyle(color: Colors.white70),
                hintText: AppStrings.t('note_hint_here'),
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: pal.secondary,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: BorderSide(color: pal.accent.withValues(alpha: 0.6)), padding: const EdgeInsets.symmetric(vertical: 13)),
                    onPressed: () => Navigator.pop(context),
                    child: Text(AppStrings.t('cancel')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.symmetric(vertical: 13)),
                    onPressed: () async {
                      await AppState.instance.saveFavorite(FavoriteVerse(
                        bookFolder: d.bookFolder,
                        bookName: d.bookName,
                        chapter: d.chapter,
                        verse: v.number,
                        text: v.text,
                        savedAt: DateTime.now().toIso8601String(),
                        note: _noteCtrl.text.trim(),
                        collection: _colCtrl.text.trim(),
                      ));
                      if (!mounted) return;
                      Navigator.pop(this.context);
                      widget.onSaved();
                    },
                    child: Text(AppStrings.t('save'), style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
