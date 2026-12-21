import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../l10n/game_bank.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../services/bible_service.dart';
import '../theme/app_theme.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});
  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  String _difficulty = 'normal';

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final s = AppState.instance;

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(
        title: Text(AppStrings.t('bible_games'), style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'SerifBible')),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: AppStrings.t('statistics'),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GameStatsScreen())).then((_) => setState(() {})),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(AppStrings.t('difficulty').toUpperCase(), style: TextStyle(color: pal.button, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.1)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'easy', label: Text(AppStrings.t('easy'))),
              ButtonSegment(value: 'normal', label: Text(AppStrings.t('normal'))),
              ButtonSegment(value: 'hard', label: Text(AppStrings.t('hard'))),
              ButtonSegment(value: 'expert', label: Text(AppStrings.t('expert'))),
            ],
            selected: {_difficulty},
            onSelectionChanged: (v) => setState(() => _difficulty = v.first),
            style: SegmentedButton.styleFrom(selectedBackgroundColor: pal.accent, selectedForegroundColor: pal.primary),
          ),
          const SizedBox(height: 16),
          _gameCard(
            context,
            pal,
            dark,
            Icons.quiz_rounded,
            AppStrings.t('game_quiz'),
            '${AppStrings.t('record')}: ${s.bestScoreFor('quiz', _difficulty)}',
            () => _open(QuizGameScreen(difficulty: _difficulty)),
          ),
          _gameCard(
            context,
            pal,
            dark,
            Icons.menu_book_rounded,
            AppStrings.t('game_complete'),
            '${AppStrings.t('record')}: ${s.bestScoreFor('complete', _difficulty)}',
            () => _open(CompleteVerseGameScreen(difficulty: _difficulty)),
          ),
          _gameCard(
            context,
            pal,
            dark,
            Icons.rule_rounded,
            AppStrings.t('game_tf'),
            '${AppStrings.t('record')}: ${s.bestScoreFor('tf', _difficulty)}',
            () => _open(TrueFalseGameScreen(difficulty: _difficulty)),
          ),
          _gameCard(
            context,
            pal,
            dark,
            Icons.auto_stories_rounded,
            AppStrings.t('game_guess_book'),
            '${AppStrings.t('record')}: ${s.bestScoreFor('guess_book', _difficulty)}',
            () => _open(GuessBookGameScreen(difficulty: _difficulty)),
          ),
          _gameCard(
            context,
            pal,
            dark,
            Icons.person_search_rounded,
            AppStrings.t('game_who_am_i'),
            '${AppStrings.t('record')}: ${s.bestScoreFor('who_am_i', _difficulty)}',
            () => _open(WhoAmIGameScreen(difficulty: _difficulty)),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _open(const GameStatsScreen()),
            icon: const Icon(Icons.bar_chart_rounded),
            label: Text('${AppStrings.t('statistics')} (${s.gameHistory.length})'),
          ),
        ],
      ),
    );
  }

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page)).then((_) {
      if (mounted) setState(() {});
    });
  }

  Widget _gameCard(BuildContext context, AppPalette pal, bool dark, IconData icon, String title, String sub, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: dark ? pal.secondary : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pal.accent.withValues(alpha: 0.55)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: pal.accent.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: pal.button),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(sub, style: const TextStyle(fontSize: 12.5))),
        trailing: Icon(Icons.chevron_right_rounded, color: pal.button),
        onTap: onTap,
      ),
    );
  }
}

int _roundCountFor(String diff) => switch (diff) {
      'easy' => 5,
      'normal' => 7,
      'hard' => 10,
      'expert' => 12,
      _ => 7,
    };

// 1. PREGUNTAS BÍBLICAS
class QuizGameScreen extends StatefulWidget {
  final String difficulty;
  const QuizGameScreen({super.key, required this.difficulty});
  @override
  State<QuizGameScreen> createState() => _QuizGameScreenState();
}

class _QuizGameScreenState extends State<QuizGameScreen> {
  final _rng = Random();
  late final Stopwatch _watch = Stopwatch()..start();
  late List<Map<String, Object>> _pool;
  int _idx = 0;
  int _score = 0;
  bool _answered = false;
  int? _picked;
  List<String> _options = [];
  String _correct = '';

  late final List<Map<String, Object>> _bank = GameBank.quizQuestions();

  @override
  void initState() {
    super.initState();
    final filtered = _bank.where((m) => widget.difficulty == 'easy' ? m['d'] == 'easy' : true).toList()..shuffle(_rng);
    _pool = filtered.take(min(_roundCountFor(widget.difficulty), filtered.length)).toList();
    _prepareQuestion();
  }

  void _prepareQuestion() {
    final m = _pool[_idx];
    final ans = List<String>.from(m['a'] as List);
    _correct = ans.first;
    ans.shuffle(_rng);
    _options = ans;
    _answered = false;
    _picked = null;
  }

  Future<void> _pick(int i) async {
    if (_answered) return;
    final ok = _options[i] == _correct;
    setState(() {
      _answered = true;
      _picked = i;
      if (ok) _score++;
    });
  }

  Future<void> _next() async {
    if (_idx + 1 < _pool.length) {
      setState(() {
        _idx++;
        _prepareQuestion();
      });
    } else {
      _watch.stop();
      await AppState.instance.recordGameMatch(GameMatchRecord(
        gameId: 'quiz',
        difficulty: widget.difficulty,
        score: _score,
        total: _pool.length,
        durationSeconds: _watch.elapsed.inSeconds,
        playedAt: DateTime.now().toIso8601String(),
      ));
      if (!mounted) return;
      await _showSummaryDialog(context, AppStrings.t('game_quiz'), _score, _pool.length, _watch.elapsed.inSeconds);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final q = _pool[_idx];

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('game_quiz'))),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${AppStrings.t('score')}: $_score / ${_pool.length}  •  ${_idx + 1}/${_pool.length}', style: TextStyle(fontWeight: FontWeight.w700, color: pal.button)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: dark ? pal.secondary : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: pal.accent.withValues(alpha: 0.5))),
                child: Text(q['q'] as String, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, fontFamily: 'SerifBible')),
              ),
              const SizedBox(height: 14),
              ...List.generate(_options.length, (i) {
                final isOk = _options[i] == _correct;
                final isPicked = _picked == i;
                Color? bg;
                if (_answered && isOk) bg = Colors.green.withValues(alpha: 0.24);
                if (_answered && isPicked && !isOk) bg = Colors.red.withValues(alpha: 0.22);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: bg ?? (dark ? pal.secondary : Colors.white), alignment: Alignment.centerLeft, padding: const EdgeInsets.all(14)),
                    onPressed: () => _pick(i),
                    child: Text(_options[i]),
                  ),
                );
              }),
              if (_answered) ...[
                const SizedBox(height: 6),
                Text(q['exp'] as String, style: const TextStyle(fontSize: 13.5)),
                const SizedBox(height: 4),
                Text('${AppStrings.t('reference')}: ${q['ref']}', style: TextStyle(color: pal.button, fontWeight: FontWeight.w700)),
                const SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: _next,
                  child: Text(_idx + 1 < _pool.length ? AppStrings.t('next') : AppStrings.t('finish')),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// 2. COMPLETA EL VERSÍCULO
class CompleteVerseGameScreen extends StatefulWidget {
  final String difficulty;
  const CompleteVerseGameScreen({super.key, required this.difficulty});
  @override
  State<CompleteVerseGameScreen> createState() => _CompleteVerseGameScreenState();
}

class _CompleteVerseGameScreenState extends State<CompleteVerseGameScreen> {
  final _rng = Random();
  late final Stopwatch _watch = Stopwatch()..start();
  bool _loading = true;
  String _masked = '';
  String _fullText = '';
  String _answer = '';
  List<String> _options = [];
  String _ref = '';
  bool _answered = false;
  String? _picked;
  int _score = 0;
  int _round = 0;
  late final int _maxRounds = _roundCountFor(widget.difficulty);
  List<BookInfo> _books = [];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _books = await BibleService.instance.loadBooks();
    if (!mounted) return;
    await _nextRound();
  }

  Future<void> _nextRound() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _answered = false;
      _picked = null;
    });
    final splitPunct = RegExp(r"['’\-—]");
    final stripNonLetters = RegExp(r'[^\p{L}\s]', unicode: true);
    for (int tries = 0; tries < 30; tries++) {
      final b = _books[_rng.nextInt(_books.length)];
      final ch = 1 + _rng.nextInt(b.chapters);
      final data = await BibleService.instance.loadChapter(b.folder, ch);
      if (!mounted) return;
      if (data.verses.isEmpty) continue;
      final v = data.verses[_rng.nextInt(data.verses.length)];
      final minLen = widget.difficulty == 'easy' ? 4 : 6;
      final words = v.text
          .replaceAll(splitPunct, ' ')
          .replaceAll(stripNonLetters, '')
          .split(RegExp(r'\s+'))
          .where((w) => w.length >= minLen)
          .toList();
      if (words.length < 4) continue;
      final correct = words[_rng.nextInt(words.length)];
      final masked = v.text.replaceFirst(
        RegExp(r'(?<!\p{L})' + RegExp.escape(correct) + r'(?!\p{L})', unicode: true),
        '______',
      );
      if (masked == v.text) continue;
      final opts = <String>{correct};
      for (final w in words) {
        if (opts.length >= 4) break;
        if (w.toLowerCase() != correct.toLowerCase()) opts.add(w);
      }
      if (opts.length < 4) {
        for (final other in data.verses) {
          if (opts.length >= 4) break;
          final more = other.text
              .replaceAll(splitPunct, ' ')
              .replaceAll(stripNonLetters, '')
              .split(RegExp(r'\s+'))
              .where((w) => w.length >= minLen);
          for (final w in more) {
            if (opts.length >= 4) break;
            if (!opts.any((e) => e.toLowerCase() == w.toLowerCase())) opts.add(w);
          }
        }
      }
      if (opts.length < 4) continue;
      final list = opts.toList()..shuffle(_rng);
      if (!mounted) return;
      setState(() {
        _masked = masked;
        _fullText = v.text;
        _answer = correct;
        _options = list;
        _ref = '${b.name} $ch:${v.number}';
        _loading = false;
      });
      return;
    }
    // Localized fallback to Genesis 1:1 if random tries didn't find enough long words
    if (!mounted) return;
    final fb = switch (AppState.instance.uiLanguage) {
      'en' => (
          'In the ______ God created the heaven and the earth.',
          'In the beginning God created the heaven and the earth.',
          'beginning',
          ['beginning', 'heaven', 'earth', 'spirit'],
          'Genesis 1:1',
        ),
      'pt' => (
          'No ______ criou Deus os céus e a terra.',
          'No princípio criou Deus os céus e a terra.',
          'princípio',
          ['princípio', 'céus', 'terra', 'espírito'],
          'Gênesis 1:1',
        ),
      'fr' => (
          'Dieu, au ______, créa les cieux et la terre;',
          'Dieu, au commencement, créa les cieux et la terre;',
          'commencement',
          ['commencement', 'cieux', 'terre', 'esprit'],
          'Genèse 1:1',
        ),
      _ => (
          'En el ______ creó Dios los cielos y la tierra.',
          'En el principio creó Dios los cielos y la tierra.',
          'principio',
          ['principio', 'cielo', 'tierra', 'espíritu'],
          'Génesis 1:1',
        ),
    };
    setState(() {
      _masked = fb.$1;
      _fullText = fb.$2;
      _answer = fb.$3;
      _options = List<String>.from(fb.$4)..shuffle(_rng);
      _ref = fb.$5;
      _loading = false;
    });
  }

  Future<void> _pick(String w) async {
    if (_answered) return;
    setState(() {
      _answered = true;
      _picked = w;
      _round++;
      if (w == _answer) _score++;
    });
  }

  Future<void> _advance() async {
    if (_round >= _maxRounds) {
      _watch.stop();
      await AppState.instance.recordGameMatch(GameMatchRecord(
        gameId: 'complete',
        difficulty: widget.difficulty,
        score: _score,
        total: _maxRounds,
        durationSeconds: _watch.elapsed.inSeconds,
        playedAt: DateTime.now().toIso8601String(),
      ));
      if (!mounted) return;
      await _showSummaryDialog(context, AppStrings.t('game_complete'), _score, _maxRounds, _watch.elapsed.inSeconds);
      if (mounted) Navigator.pop(context);
    } else {
      await _nextRound();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('game_complete'))),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: pal.accent))
          : SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('${AppStrings.t('score')}: $_score / $_maxRounds', style: TextStyle(fontWeight: FontWeight.w700, color: pal.button)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: dark ? pal.secondary : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: pal.accent.withValues(alpha: 0.5))),
                      child: Text(_answered ? _fullText : _masked, style: const TextStyle(fontSize: 17, height: 1.5, fontFamily: 'SerifBible')),
                    ),
                    const SizedBox(height: 6),
                    Text(_ref, style: TextStyle(color: pal.button, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 14),
                    ..._options.map((o) {
                      Color? bg;
                      if (_answered && o == _answer) bg = Colors.green.withValues(alpha: 0.25);
                      if (_answered && o == _picked && o != _answer) bg = Colors.red.withValues(alpha: 0.22);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: bg ?? (dark ? pal.secondary : Colors.white), padding: const EdgeInsets.all(14)),
                          onPressed: () => _pick(o),
                          child: Text(o),
                        ),
                      );
                    }),
                    if (_answered) ...[
                      const SizedBox(height: 18),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                        onPressed: _advance,
                        child: Text(_round < _maxRounds ? AppStrings.t('next') : AppStrings.t('finish')),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}

// 3. VERDADERO O FALSO
class TrueFalseGameScreen extends StatefulWidget {
  final String difficulty;
  const TrueFalseGameScreen({super.key, required this.difficulty});
  @override
  State<TrueFalseGameScreen> createState() => _TrueFalseGameScreenState();
}

class _TrueFalseGameScreenState extends State<TrueFalseGameScreen> {
  final _rng = Random();
  late final Stopwatch _watch = Stopwatch()..start();
  late List<Map<String, Object>> _pool;
  int _idx = 0;
  int _score = 0;
  bool _answered = false;
  bool? _picked;

  late final List<Map<String, Object>> _items = GameBank.trueFalseItems();

  @override
  void initState() {
    super.initState();
    final copy = List<Map<String, Object>>.from(_items)..shuffle(_rng);
    _pool = copy.take(min(_roundCountFor(widget.difficulty), copy.length)).toList();
  }

  void _pick(bool val) {
    if (_answered) return;
    final ok = val == (_pool[_idx]['v'] as bool);
    setState(() {
      _answered = true;
      _picked = val;
      if (ok) _score++;
    });
  }

  Future<void> _next() async {
    if (_idx + 1 < _pool.length) {
      setState(() {
        _idx++;
        _answered = false;
        _picked = null;
      });
    } else {
      _watch.stop();
      await AppState.instance.recordGameMatch(GameMatchRecord(
        gameId: 'tf',
        difficulty: widget.difficulty,
        score: _score,
        total: _pool.length,
        durationSeconds: _watch.elapsed.inSeconds,
        playedAt: DateTime.now().toIso8601String(),
      ));
      if (!mounted) return;
      await _showSummaryDialog(context, AppStrings.t('game_tf'), _score, _pool.length, _watch.elapsed.inSeconds);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final item = _pool[_idx];
    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('game_tf'))),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${AppStrings.t('score')}: $_score / ${_pool.length}  •  ${_idx + 1}/${_pool.length}', style: TextStyle(fontWeight: FontWeight.w700, color: pal.button)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: dark ? pal.secondary : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: pal.accent.withValues(alpha: 0.5))),
                child: Text(item['s'] as String, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, fontFamily: 'SerifBible')),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: _picked == true ? pal.accent : null, padding: const EdgeInsets.symmetric(vertical: 16)),
                      onPressed: () => _pick(true),
                      child: Text(AppStrings.t('true_label')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: _picked == false ? pal.accent : null, padding: const EdgeInsets.symmetric(vertical: 16)),
                      onPressed: () => _pick(false),
                      child: Text(AppStrings.t('false_label')),
                    ),
                  ),
                ],
              ),
              if (_answered) ...[
                const SizedBox(height: 16),
                Text((_picked == (item['v'] as bool)) ? AppStrings.t('correct') : AppStrings.t('incorrect'), style: TextStyle(fontWeight: FontWeight.w800, color: (_picked == (item['v'] as bool)) ? Colors.green : Colors.redAccent)),
                const SizedBox(height: 6),
                Text(item['exp'] as String),
                const SizedBox(height: 4),
                Text('${AppStrings.t('reference')}: ${item['ref']}', style: TextStyle(color: pal.button, fontWeight: FontWeight.w700)),
                const SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: _next,
                  child: Text(_idx + 1 < _pool.length ? AppStrings.t('next') : AppStrings.t('finish')),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// 4. ADIVINA EL LIBRO
class GuessBookGameScreen extends StatefulWidget {
  final String difficulty;
  const GuessBookGameScreen({super.key, required this.difficulty});
  @override
  State<GuessBookGameScreen> createState() => _GuessBookGameScreenState();
}

class _GuessBookGameScreenState extends State<GuessBookGameScreen> {
  final _rng = Random();
  late final Stopwatch _watch = Stopwatch()..start();
  List<BookInfo> _books = [];
  BookInfo? _target;
  List<BookInfo> _options = [];
  int _clueCount = 1;
  bool _answered = false;
  String? _pickedFolder;
  int _score = 0;
  int _round = 0;
  late final int _maxRounds = _roundCountFor(widget.difficulty);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _books = await BibleService.instance.loadBooks();
    _nextRound();
  }

  void _nextRound() {
    final target = _books[_rng.nextInt(_books.length)];
    final opts = <BookInfo>{target};
    while (opts.length < 4) {
      opts.add(_books[_rng.nextInt(_books.length)]);
    }
    setState(() {
      _target = target;
      _options = opts.toList()..shuffle(_rng);
      _clueCount = 1;
      _answered = false;
      _pickedFolder = null;
      _loading = false;
    });
  }

  Future<void> _pick(BookInfo b) async {
    if (_answered || _target == null) return;
    setState(() {
      _answered = true;
      _pickedFolder = b.folder;
      _round++;
      if (b.folder == _target!.folder) _score++;
    });
  }

  Future<void> _advance() async {
    if (_round >= _maxRounds) {
      _watch.stop();
      await AppState.instance.recordGameMatch(GameMatchRecord(
        gameId: 'guess_book',
        difficulty: widget.difficulty,
        score: _score,
        total: _maxRounds,
        durationSeconds: _watch.elapsed.inSeconds,
        playedAt: DateTime.now().toIso8601String(),
      ));
      if (!mounted) return;
      await _showSummaryDialog(context, AppStrings.t('game_guess_book'), _score, _maxRounds, _watch.elapsed.inSeconds);
      if (mounted) Navigator.pop(context);
    } else {
      _nextRound();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (_loading || _target == null) return Scaffold(appBar: AppBar(title: Text(AppStrings.t('game_guess_book'))), body: const Center(child: CircularProgressIndicator()));

    final t = _target!;
    final clues = [
      '${AppStrings.t('testament_label')}: ${t.isOld ? AppStrings.t('old_testament_flat') : AppStrings.t('new_testament_flat')}',
      '${AppStrings.t('chapter_count_label')}: ${t.chapters}',
      '${AppStrings.t('canon_pos_label')}: #${t.order} / 66',
      '${AppStrings.t('initial_letter_label')}: "${t.name[0]}"',
    ];

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('game_guess_book'))),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${AppStrings.t('score')}: $_score / $_maxRounds', style: TextStyle(fontWeight: FontWeight.w700, color: pal.button)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: dark ? pal.secondary : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: pal.accent.withValues(alpha: 0.5))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < _clueCount; i++)
                      Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('• ${clues[i]}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
                    if (!_answered && _clueCount < clues.length)
                      TextButton(onPressed: () => setState(() => _clueCount++), child: Text(AppStrings.t('next_clue'))),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ..._options.map((b) {
                Color? bg;
                if (_answered && b.folder == t.folder) bg = Colors.green.withValues(alpha: 0.25);
                if (_answered && b.folder == _pickedFolder && b.folder != t.folder) bg = Colors.red.withValues(alpha: 0.22);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: bg ?? (dark ? pal.secondary : Colors.white), padding: const EdgeInsets.all(14)),
                    onPressed: () => _pick(b),
                    child: Text(b.name),
                  ),
                );
              }),
              if (_answered) ...[
                const SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: _advance,
                  child: Text(_round < _maxRounds ? AppStrings.t('next') : AppStrings.t('finish')),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// 5. ¿QUIÉN SOY?
class WhoAmIGameScreen extends StatefulWidget {
  final String difficulty;
  const WhoAmIGameScreen({super.key, required this.difficulty});
  @override
  State<WhoAmIGameScreen> createState() => _WhoAmIGameScreenState();
}

class _WhoAmIGameScreenState extends State<WhoAmIGameScreen> {
  final _rng = Random();
  late final Stopwatch _watch = Stopwatch()..start();
  late List<Map<String, Object>> _pool;
  int _idx = 0;
  int _cluesShown = 1;
  int _score = 0;
  bool _answered = false;
  String? _picked;
  List<String> _options = [];

  late final List<Map<String, Object>> _characters = GameBank.whoAmICharacters();

  @override
  void initState() {
    super.initState();
    final list = List<Map<String, Object>>.from(_characters)..shuffle(_rng);
    _pool = list.take(min(_roundCountFor(widget.difficulty), list.length)).toList();
    _prepareRound();
  }

  void _prepareRound() {
    _options = List<String>.from(_pool[_idx]['opts'] as List)..shuffle(_rng);
    _cluesShown = 1;
    _answered = false;
    _picked = null;
  }

  void _pick(String name) {
    if (_answered) return;
    final correct = _pool[_idx]['name'] as String;
    setState(() {
      _answered = true;
      _picked = name;
      if (name == correct) {
        _score += (4 - _cluesShown).clamp(1, 3);
      }
    });
  }

  Future<void> _next() async {
    if (_idx + 1 < _pool.length) {
      setState(() {
        _idx++;
        _prepareRound();
      });
    } else {
      _watch.stop();
      await AppState.instance.recordGameMatch(GameMatchRecord(
        gameId: 'who_am_i',
        difficulty: widget.difficulty,
        score: _score,
        total: _pool.length * 3,
        durationSeconds: _watch.elapsed.inSeconds,
        playedAt: DateTime.now().toIso8601String(),
      ));
      if (!mounted) return;
      await _showSummaryDialog(context, AppStrings.t('game_who_am_i'), _score, _pool.length * 3, _watch.elapsed.inSeconds);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final c = _pool[_idx];
    final clues = c['clues'] as List<String>;
    final correct = c['name'] as String;

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('game_who_am_i'))),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${AppStrings.t('score')}: $_score  •  ${_idx + 1}/${_pool.length}', style: TextStyle(fontWeight: FontWeight.w700, color: pal.button)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: dark ? pal.secondary : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: pal.accent.withValues(alpha: 0.5))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < _cluesShown; i++)
                      Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('${AppStrings.t('clue_label')} ${i + 1}: ${clues[i]}', style: const TextStyle(fontSize: 15.5, fontFamily: 'SerifBible'))),
                    if (!_answered && _cluesShown < clues.length)
                      TextButton.icon(
                        onPressed: () => setState(() => _cluesShown++),
                        icon: const Icon(Icons.lightbulb_outline_rounded),
                        label: Text(AppStrings.t('show_next_clue')),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ..._options.map((o) {
                Color? bg;
                if (_answered && o == correct) bg = Colors.green.withValues(alpha: 0.25);
                if (_answered && o == _picked && o != correct) bg = Colors.red.withValues(alpha: 0.22);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: bg ?? (dark ? pal.secondary : Colors.white), padding: const EdgeInsets.all(14)),
                    onPressed: () => _pick(o),
                    child: Text(o),
                  ),
                );
              }),
              if (_answered) ...[
                Text(c['exp'] as String),
                const SizedBox(height: 4),
                Text('${AppStrings.t('reference')}: ${c['ref']}', style: TextStyle(color: pal.button, fontWeight: FontWeight.w700)),
                const SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: _next,
                  child: Text(_idx + 1 < _pool.length ? AppStrings.t('next') : AppStrings.t('finish')),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showSummaryDialog(BuildContext context, String title, int score, int total, int secs) {
  final pct = total == 0 ? 0 : ((score / total) * 100).round();
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('$title — ${AppStrings.t('round_result')}'),
      content: Text('${AppStrings.t('score')}: $score / $total ($pct%)\n${AppStrings.t('time_label')}: ${secs}s\n\n${AppStrings.t('score_saved_msg')}'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.t('close')))],
    ),
  );
}

class GameStatsScreen extends StatelessWidget {
  const GameStatsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final records = s.gameHistory;
    final played = records.length;
    final won = records.where((r) => r.total > 0 && (r.score / r.total) >= 0.6).length;
    int sumScore = 0;
    int sumTotal = 0;
    final counts = <String, int>{};
    for (final r in records) {
      sumScore += r.score;
      sumTotal += r.total;
      counts[r.gameId] = (counts[r.gameId] ?? 0) + 1;
    }
    final accuracy = sumTotal == 0 ? 0 : ((sumScore / sumTotal) * 100).round();
    String favGame = '—';
    if (counts.isNotEmpty) {
      final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
      favGame = top.key;
    }

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: Text(AppStrings.t('statistics'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _statTile(AppStrings.t('games_played'), '$played', pal, dark),
          _statTile(AppStrings.t('games_won'), '$won', pal, dark),
          _statTile(AppStrings.t('accuracy'), '$accuracy%', pal, dark),
          _statTile(AppStrings.t('most_played_game'), favGame, pal, dark),
          const SizedBox(height: 16),
          Text(AppStrings.t('match_history'), style: TextStyle(color: pal.button, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (records.isEmpty)
            Text(AppStrings.t('no_matches'))
          else
            ...records.take(30).map((r) => Card(
                  color: dark ? pal.secondary : Colors.white,
                  child: ListTile(
                    title: Text('${r.gameId} (${r.difficulty})'),
                    subtitle: Text('${r.durationSeconds}s • ${r.playedAt.split('T').first}'),
                    trailing: Text('${r.score}/${r.total}', style: TextStyle(fontWeight: FontWeight.w800, color: pal.button)),
                  ),
                )),
        ],
      ),
    );
  }

  Widget _statTile(String label, String val, AppPalette pal, bool dark) => Card(
        color: dark ? pal.secondary : Colors.white,
        child: ListTile(
          title: Text(label),
          trailing: Text(val, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: pal.button)),
        ),
      );
}
