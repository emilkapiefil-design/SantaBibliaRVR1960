import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../services/app_state.dart';
import '../services/bible_service.dart';
import '../services/bible_versions_service.dart';
import '../services/notification_service.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import 'reader_screen.dart';
import 'library_screen.dart';
import 'testament_screen.dart';
import 'favorites_screen.dart';
import 'notes_screen.dart';
import 'plan_screen.dart';
import 'search_screen.dart';
import 'history_screen.dart';
import 'games_screen.dart';
import 'share_screen.dart';
import 'more_screen.dart';
import 'settings_screen.dart';
import 'appearance_screen.dart';
import 'language_versions_screen.dart';
import 'reading_progress_screen.dart';
import 'voice_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _navIndex = 0;
  late Future<_HomeData> _future;
  String _loadedDaySlot = '';

  String _currentDaySlot() {
    final now = DateTime.now();
    final slot = NotificationService.currentSlotFor(now);
    return '${now.year}-${now.month}-${now.day}-$slot';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadedDaySlot = _currentDaySlot();
    _future = _load();
    AppState.instance.addListener(_onState);
    NotificationService.instance.pendingVerseNotifier.addListener(_onPendingNotificationVerse);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkPendingNotificationVerse());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AppState.instance.removeListener(_onState);
    NotificationService.instance.pendingVerseNotifier.removeListener(_onPendingNotificationVerse);
    super.dispose();
  }

  void _onPendingNotificationVerse() {
    if (mounted) _checkPendingNotificationVerse();
  }

  void _checkPendingNotificationVerse() {
    final target = NotificationService.instance.consumePendingVerse();
    if (target != null && mounted) {
      Navigator.of(context).popUntil((r) => r.isFirst);
      _openReader(target.folder, target.chapter, verse: target.verse);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      NotificationService.instance.refreshOnResume();
      final nowSlot = _currentDaySlot();
      if (nowSlot != _loadedDaySlot) {
        _loadedDaySlot = nowSlot;
        setState(() {
          _future = _load();
        });
      }
    }
  }

  String _loadedVersion = AppState.instance.bibleVersion;
  String _loadedProgressKey = '';

  void _onState() {
    if (!mounted) return;
    final p = AppState.instance.progress;
    final pKey = '${p.bookFolder}|${p.chapter}|${p.verse}|${p.updatedAt}';
    if (_loadedVersion != AppState.instance.bibleVersion || _loadedProgressKey != pKey) {
      _loadedVersion = AppState.instance.bibleVersion;
      _loadedProgressKey = pKey;
      _future = _load();
    }
    setState(() {});
  }

  Future<_HomeData> _load() async {
    final books = await BibleService.instance.loadBooks();
    final votd = await _pickVerseOfDay(books);
    final p = AppState.instance.progress;
    String pBook = p.bookName;
    String pText = p.text;
    try {
      final b = books.firstWhere((x) => x.folder == p.bookFolder, orElse: () => books.first);
      final v = await BibleService.instance.getVerse(p.bookFolder, p.chapter, p.verse);
      pBook = b.name;
      if (v != null) pText = v.text;
    } catch (_) {}
    return _HomeData(books: books, votd: votd, progressBookName: pBook, progressText: pText);
  }

  Future<_Votd> _pickVerseOfDay(List<BookInfo> books) async {
    final now = DateTime.now();
    final slot = NotificationService.currentSlotFor(now);
    final picked = await NotificationService.pickVerseFor(now, slot);
    final book = books.firstWhere((b) => b.folder == picked.folder, orElse: () => books.first);
    return _Votd(
      book: book,
      chapter: picked.chapter,
      verse: picked.verse,
      text: picked.text,
    );
  }

  void _openReader(String folder, int chapter, {int verse = 1}) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ReaderScreen(initialFolder: folder, initialChapter: chapter, initialVerse: verse),
    ));
    if (mounted) setState(() {});
  }

  void _go(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page)).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgTop = isDark ? const Color(0xFF040A17) : pal.primary;
    final bgMid = isDark ? const Color(0xFF08142B) : pal.secondary;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
      backgroundColor: isDark ? bgTop : const Color(0xFFF7F0DE),
      drawer: _buildDrawer(context, pal),
      body: FutureBuilder<_HomeData>(
        future: _future,
        builder: (context, snap) {
          final data = snap.data;
          return Container(
            decoration: isDark
                ? BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [bgTop, bgMid, bgTop],
                    ),
                  )
                : const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/parchment_bg.jpg'),
                      fit: BoxFit.cover,
                    ),
                  ),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHero(context, pal, isDark)),
                SliverToBoxAdapter(child: _buildBody(context, data, pal)),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomNav(context, pal),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AppPalette pal) {
    return Drawer(
      backgroundColor: pal.primary,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 18),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: pal.accent.withValues(alpha: 0.35))),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: pal.accent, width: 1.5),
                      color: pal.accent.withValues(alpha: 0.14),
                    ),
                    child: Icon(Icons.menu_book_rounded, color: pal.accent, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.t('app_title'),
                          style: TextStyle(
                            color: pal.accent,
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'SerifBible',
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Reina-Valera 1960',
                          style: TextStyle(
                            color: AppColors.cream.withValues(alpha: 0.85),
                            fontSize: 12.5,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _drawerItem(Icons.menu_book_rounded, AppStrings.t('nav_library'), () => _go(const LibraryScreen()), pal),
                  _drawerItem(Icons.book_rounded, AppStrings.t('old_testament_flat'), () => _go(const TestamentScreen(testament: 'old')), pal),
                  _drawerItem(Icons.auto_stories_rounded, AppStrings.t('new_testament_flat'), () => _go(const TestamentScreen(testament: 'new')), pal),
                  _drawerItem(Icons.checklist_rounded, AppStrings.t('book_progress'), () => _go(const ReadingProgressScreen()), pal),
                  _drawerItem(Icons.star_rounded, AppStrings.t('favorites'), () => _go(const FavoritesScreen()), pal),
                  _drawerItem(Icons.edit_note_rounded, AppStrings.t('notes'), () => _go(const NotesScreen()), pal),
                  _drawerItem(Icons.event_available_rounded, AppStrings.t('reading_plan'), () => _go(const PlanScreen()), pal),
                  _drawerItem(Icons.search_rounded, AppStrings.t('search_verses'), () => _go(const SearchScreen()), pal),
                  _drawerItem(Icons.history_rounded, AppStrings.t('history'), () => _go(const HistoryScreen()), pal),
                  _drawerItem(Icons.videogame_asset_rounded, AppStrings.t('bible_games'), () => _go(const GamesScreen()), pal),
                  _drawerItem(Icons.share_rounded, AppStrings.t('share_word'), () => _go(const ShareVerseScreen()), pal),
                  Divider(color: pal.accent.withValues(alpha: 0.25), height: 22),
                  _drawerItem(Icons.palette_rounded, AppStrings.t('customize_appearance'), () => _go(const AppearanceScreen()), pal),
                  _drawerItem(Icons.translate_rounded, AppStrings.t('language_and_bible'), () => _go(const LanguageVersionsScreen()), pal),
                  _drawerItem(Icons.record_voice_over_rounded, AppStrings.t('voice_audio_settings'), () => _go(const VoiceSettingsScreen()), pal),
                  _drawerItem(Icons.settings_rounded, AppStrings.t('settings'), () => _go(const SettingsScreen()), pal),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap, AppPalette pal) {
    return ListTile(
      leading: Icon(icon, color: pal.accent, size: 22),
      title: Text(title, style: const TextStyle(color: AppColors.cream, fontSize: 15, fontWeight: FontWeight.w500)),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }

  Widget _buildHero(BuildContext context, AppPalette pal, bool isDark) {
    final topPad = MediaQuery.of(context).padding.top;
    final fadeColor = isDark ? const Color(0xFF040A17) : const Color(0xFFF3E6CA);
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        SizedBox(
          height: 235 + topPad,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/home_hero.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.45, 0.82, 1.0],
                    colors: [
                      Colors.black.withValues(alpha: 0.28),
                      Colors.transparent,
                      fadeColor.withValues(alpha: 0.78),
                      fadeColor,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: topPad + 8,
          left: 14,
          child: Builder(
            builder: (ctx) => Material(
              color: Colors.black.withValues(alpha: 0.25),
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: AppStrings.t('more_title'),
                icon: Icon(Icons.menu_rounded, color: pal.accent, size: 28),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
          ),
        ),
        Positioned(
          top: topPad + 8,
          right: 14,
          child: Material(
            color: Colors.black.withValues(alpha: 0.25),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: AppStrings.t('settings'),
              icon: Icon(Icons.settings_rounded, color: pal.accent, size: 26),
              onPressed: () => _go(const SettingsScreen()),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFFFFF), Color(0xFFF6DF97), Color(0xFFD6A84E)],
                ).createShader(bounds),
                child: Text(
                  AppStrings.t('app_title'),
                  style: const TextStyle(
                    fontFamily: 'SerifBible',
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.4,
                    shadows: [
                      Shadow(color: Colors.black87, blurRadius: 12, offset: Offset(0, 3)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 1.5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.transparent, pal.accent]),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3.5),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFCE79C), Color(0xFFE5B44B), Color(0xFFC58F28)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFFF3C4), width: 0.8),
                      boxShadow: const [
                        BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 2)),
                      ],
                    ),
                    child: Text(
                      BibleVersionsService.instance.byId(AppState.instance.bibleVersion).shortCode,
                      style: const TextStyle(
                        fontFamily: 'SerifBible',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0A1D42),
                        letterSpacing: 1.4,
                      ),
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 1.5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [pal.accent, Colors.transparent]),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, _HomeData? data, AppPalette pal) {
    final p = AppState.instance.progress;
    final votd = data?.votd;
    final dayNumber = '${DateTime.now().day}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
      child: Column(
        children: [
          // Versículo del Día Card
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: votd == null ? null : () => _openReader(votd.book.folder, votd.chapter, verse: votd.verse),
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                image: const DecorationImage(
                  image: AssetImage('assets/images/parchment_bg.jpg'),
                  fit: BoxFit.cover,
                ),
                border: Border.all(color: pal.accent, width: 1.6),
                boxShadow: const [
                  BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Calendar badge
                  Container(
                    width: 62,
                    height: 68,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFBFA87E), width: 1.2),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 5, offset: Offset(0, 2)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 18,
                          decoration: const BoxDecoration(
                            color: Color(0xFFB52222),
                            borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(
                              4,
                              (_) => Container(
                                width: 4,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE7E2D8),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              dayNumber,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1F2733),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: pal.primary,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: pal.accent, width: 0.8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.menu_book_rounded, color: pal.accent, size: 14),
                              const SizedBox(width: 6),
                              Text(
                                AppStrings.t('votd'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          votd == null ? '...' : '“${votd.text}”',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'SerifBible',
                            fontStyle: FontStyle.italic,
                            fontSize: 13.2,
                            height: 1.32,
                            color: Color(0xFF1D1810),
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (votd != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                            decoration: BoxDecoration(
                              color: pal.primary,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '${votd.book.name} ${votd.chapter}:${votd.verse}',
                              style: TextStyle(
                                color: pal.accent,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _goldArrowButton(pal),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Continuar Leyendo Card
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openReader(p.bookFolder, p.chapter, verse: p.verse),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [pal.secondary, const Color(0xFF12458A), pal.primary],
                ),
                border: Border.all(color: pal.accent.withValues(alpha: 0.78), width: 1.2),
                boxShadow: const [
                  BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 3)),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: pal.accent.withValues(alpha: 0.45)),
                    ),
                    child: const Icon(Icons.menu_book_rounded, color: AppColors.cream, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.t('continue_reading'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${data?.progressBookName ?? p.bookName} ${p.chapter}:${p.verse}',
                          style: TextStyle(
                            color: pal.accent,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'SerifBible',
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '“${data?.progressText ?? p.text}”',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.cream.withValues(alpha: 0.9),
                            fontStyle: FontStyle.italic,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _goldArrowButton(pal),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Quick access 2-column grid matching the reference
          Row(
            children: [
              Expanded(
                child: _quickPill(
                  icon: Icons.book_rounded,
                  label: AppStrings.t('old_testament'),
                  onTap: () => _go(const TestamentScreen(testament: 'old')),
                  pal: pal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _quickPill(
                  icon: Icons.auto_stories_rounded,
                  label: AppStrings.t('new_testament'),
                  onTap: () => _go(const TestamentScreen(testament: 'new')),
                  pal: pal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _quickPill(
                  icon: Icons.star_rounded,
                  label: AppStrings.t('favorites'),
                  onTap: () => _go(const FavoritesScreen()),
                  pal: pal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _quickPill(
                  icon: Icons.edit_note_rounded,
                  label: AppStrings.t('notes'),
                  onTap: () => _go(const NotesScreen()),
                  pal: pal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _quickPill(
                  icon: Icons.event_available_rounded,
                  label: AppStrings.t('reading_plan'),
                  onTap: () => _go(const PlanScreen()),
                  pal: pal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _quickPill(
                  icon: Icons.search_rounded,
                  label: AppStrings.t('search_verses'),
                  onTap: () => _go(const SearchScreen()),
                  pal: pal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _quickPill(
                  icon: Icons.history_rounded,
                  label: AppStrings.t('history'),
                  onTap: () => _go(const HistoryScreen()),
                  pal: pal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _darkModePill(pal),
              ),
            ],
          ),
          const SizedBox(height: 9),
          // Juegos Bíblicos full-width gold-accent button
          _quickPill(
            icon: Icons.videogame_asset_rounded,
            label: AppStrings.t('bible_games'),
            onTap: () => _go(const GamesScreen()),
            pal: pal,
          ),
        ],
      ),
    );
  }

  Widget _goldArrowButton(AppPalette pal) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFCE694), Color(0xFFE0AC3E)],
        ),
        border: Border.all(color: const Color(0xFFFFF4C7), width: 1),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Icon(Icons.chevron_right_rounded, color: pal.primary, size: 24),
    );
  }

  Widget _quickPill({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required AppPalette pal,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [pal.secondary, pal.primary],
          ),
          border: Border.all(color: pal.accent.withValues(alpha: 0.72), width: 1.15),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: pal.accent, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _darkModePill(AppPalette pal) {
    final s = AppState.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => s.setDark(!isDark),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [pal.secondary, pal.primary],
          ),
          border: Border.all(color: pal.accent.withValues(alpha: 0.72), width: 1.15),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.palette_rounded, color: pal.accent, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                AppStrings.t('dark_mode'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            Transform.scale(
              scale: 0.78,
              child: Switch(
                value: isDark,
                activeThumbColor: pal.primary,
                activeTrackColor: pal.accent,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xFF1D4D8C),
                onChanged: (v) => s.setDark(v),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, AppPalette pal) {
    return Container(
      decoration: BoxDecoration(
        color: pal.primary,
        border: Border(top: BorderSide(color: pal.accent, width: 1.8)),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 12, offset: Offset(0, -3))],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              _navItem(0, Icons.home_rounded, AppStrings.t('nav_home'), pal, () => setState(() => _navIndex = 0)),
              _navItem(1, Icons.menu_book_rounded, AppStrings.t('nav_library'), pal, () => _go(const LibraryScreen())),
              _navItem(2, Icons.favorite_rounded, AppStrings.t('nav_favorites'), pal, () => _go(const FavoritesScreen())),
              _navItem(3, Icons.share_rounded, AppStrings.t('nav_share'), pal, () => _go(const ShareVerseScreen())),
              _navItem(4, Icons.person_rounded, AppStrings.t('nav_more'), pal, () => _go(const MoreScreen())),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int idx, IconData icon, String label, AppPalette pal, VoidCallback onTap) {
    final active = _navIndex == idx;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: active ? pal.accent : Colors.white.withValues(alpha: 0.85), size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: active ? pal.accent : Colors.white.withValues(alpha: 0.85),
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeData {
  final List<BookInfo> books;
  final _Votd votd;
  final String progressBookName;
  final String progressText;
  _HomeData({
    required this.books,
    required this.votd,
    required this.progressBookName,
    required this.progressText,
  });
}

class _Votd {
  final BookInfo book;
  final int chapter;
  final int verse;
  final String text;
  _Votd({required this.book, required this.chapter, required this.verse, required this.text});
}
