import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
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
            label: Text('${AppStrings.t('statistics')} (${s.gameHistory.length} partidas)'),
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

  static const List<Map<String, Object>> _bank = [
    {'d': 'easy', 'q': '¿Quién construyó el arca?', 'a': ['Noé', 'Moisés', 'Abraham', 'David'], 'ref': 'Génesis 6:14', 'exp': 'Dios mandó a Noé construir el arca para salvar a su familia del diluvio.'},
    {'d': 'easy', 'q': '¿En qué libro comienza la Biblia?', 'a': ['Génesis', 'Éxodo', 'Salmos', 'Mateo'], 'ref': 'Génesis 1:1', 'exp': 'Génesis relata la creación del mundo y los inicios del pueblo de Israel.'},
    {'d': 'easy', 'q': '¿Quién derrotó a Goliat?', 'a': ['David', 'Saúl', 'Sansón', 'Josué'], 'ref': '1 Samuel 17:50', 'exp': 'David venció al filisteo Goliat con una honda y una piedra confiando en Dios.'},
    {'d': 'easy', 'q': '¿Dónde nació Jesús?', 'a': ['Belén', 'Nazaret', 'Jerusalén', 'Egipto'], 'ref': 'Mateo 2:1', 'exp': 'Jesús nació en Belén de Judea en días del rey Herodes.'},
    {'d': 'easy', 'q': '¿Cuál es el último libro de la Biblia?', 'a': ['Apocalipsis', 'Judas', 'Hebreos', 'Malaquías'], 'ref': 'Apocalipsis 22:21', 'exp': 'Apocalipsis es el libro profético final del Nuevo Testamento.'},
    {'d': 'normal', 'q': '¿Cuántos días y noches llovió en el diluvio?', 'a': ['40', '7', '12', '100'], 'ref': 'Génesis 7:12', 'exp': 'Hubo lluvia sobre la tierra cuarenta días y cuarenta noches.'},
    {'d': 'normal', 'q': '¿Quién fue lanzado al foso de los leones?', 'a': ['Daniel', 'Jeremías', 'Elías', 'José'], 'ref': 'Daniel 6:16', 'exp': 'Daniel fue librado milagrosamente por Dios en el foso de los leones.'},
    {'d': 'normal', 'q': '¿Quién negó a Jesús tres veces?', 'a': ['Pedro', 'Juan', 'Judas', 'Tomás'], 'ref': 'Lucas 22:61-62', 'exp': 'Pedro negó a Jesús tres veces antes que cantara el gallo.'},
    {'d': 'normal', 'q': '¿Cuántos libros tiene la Biblia (RVR1960)?', 'a': ['66', '73', '39', '27'], 'ref': 'Canon bíblico', 'exp': '39 libros en el Antiguo Testamento y 27 en el Nuevo Testamento.'},
    {'d': 'hard', 'q': '¿Quién sucedió a Moisés como líder de Israel?', 'a': ['Josué', 'Caleb', 'Aarón', 'Gedeón'], 'ref': 'Josué 1:1-2', 'exp': 'Josué hijo de Nun fue comisionado para cruzar el Jordán.'},
    {'d': 'hard', 'q': '¿Qué profeta fue arrebatado en un torbellino con carro de fuego?', 'a': ['Elías', 'Eliseo', 'Isaías', 'Ezequiel'], 'ref': '2 Reyes 2:11', 'exp': 'Elías subió al cielo en un torbellino ante Eliseo.'},
    {'d': 'expert', 'q': '¿Quién fue el primer rey de Israel?', 'a': ['Saúl', 'David', 'Salomón', 'Samuel'], 'ref': '1 Samuel 10:1', 'exp': 'Samuel ungió a Saúl hijo de Cis como primer rey de Israel.'},
    {'d': 'expert', 'q': '¿En qué isla estuvo desterrado el apóstol Juan?', 'a': ['Patmos', 'Chipre', 'Creta', 'Malta'], 'ref': 'Apocalipsis 1:9', 'exp': 'Juan estaba en la isla llamada Patmos por causa de la palabra de Dios.'},
  ];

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
      await _showSummaryDialog(context, 'Preguntas bíblicas', _score, _pool.length, _watch.elapsed.inSeconds);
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
      appBar: AppBar(title: const Text('Preguntas bíblicas')),
      body: Padding(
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
              Text('Referencia: ${q['ref']}', style: TextStyle(color: pal.button, fontWeight: FontWeight.w700)),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: _next,
                child: Text(_idx + 1 < _pool.length ? AppStrings.t('next') : 'Finalizar'),
              ),
            ],
          ],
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
    await _nextRound();
  }

  Future<void> _nextRound() async {
    setState(() {
      _loading = true;
      _answered = false;
      _picked = null;
    });
    for (int tries = 0; tries < 30; tries++) {
      final b = _books[_rng.nextInt(_books.length)];
      final ch = 1 + _rng.nextInt(b.chapters);
      final data = await BibleService.instance.loadChapter(b.folder, ch);
      if (data.verses.isEmpty) continue;
      final v = data.verses[_rng.nextInt(data.verses.length)];
      final minLen = widget.difficulty == 'easy' ? 4 : 6;
      final words = v.text.replaceAll(RegExp(r'[^A-Za-zÁÉÍÓÚÜÑáéíóúüñ\s]'), '').split(RegExp(r'\s+')).where((w) => w.length >= minLen).toList();
      if (words.length < 4) continue;
      final correct = words[_rng.nextInt(words.length)];
      final masked = v.text.replaceFirst(RegExp('\\b${RegExp.escape(correct)}\\b'), '______');
      if (masked == v.text) continue;
      final opts = <String>{correct};
      for (final w in words) {
        if (opts.length >= 4) break;
        if (w.toLowerCase() != correct.toLowerCase()) opts.add(w);
      }
      while (opts.length < 4) {
        opts.add('palabra${opts.length}');
      }
      final list = opts.toList()..shuffle(_rng);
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
    // Safe fallback to Genesis 1:1 if random tries didn't find enough long words
    setState(() {
      _masked = 'En el ______ creó Dios los cielos y la tierra.';
      _fullText = 'En el principio creó Dios los cielos y la tierra.';
      _answer = 'principio';
      _options = ['principio', 'cielo', 'tierra', 'espíritu']..shuffle(_rng);
      _ref = 'Génesis 1:1';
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
      await _showSummaryDialog(context, 'Completa el versículo', _score, _maxRounds, _watch.elapsed.inSeconds);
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
      appBar: AppBar(title: const Text('Completa el versículo')),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: pal.accent))
          : Padding(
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
                    const Spacer(),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                      onPressed: _advance,
                      child: Text(_round < _maxRounds ? AppStrings.t('next') : 'Finalizar'),
                    ),
                  ],
                ],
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

  static const List<Map<String, Object>> _items = [
    {'s': 'Moisés recibió las tablas de la ley en el monte Sinaí.', 'v': true, 'ref': 'Éxodo 31:18', 'exp': 'Dios entregó a Moisés dos tablas de piedra escritas en el monte Sinaí.'},
    {'s': 'El libro de Salmos está en el Nuevo Testamento.', 'v': false, 'ref': 'Antiguo Testamento', 'exp': 'Salmos pertenece al Antiguo Testamento.'},
    {'s': 'Jonás estuvo tres días y tres noches en el vientre de un gran pez.', 'v': true, 'ref': 'Jonás 1:17', 'exp': 'Jehová preparó un gran pez que tragó a Jonás por tres días y tres noches.'},
    {'s': 'David fue el hermano mayor de todos los hijos de Isaí.', 'v': false, 'ref': '1 Samuel 16:11', 'exp': 'David era el menor de los hijos de Isaí.'},
    {'s': 'Jesús alimentó a cinco mil hombres con cinco panes y dos peces.', 'v': true, 'ref': 'Mateo 14:17-21', 'exp': 'Todos comieron y se saciaron, y recogieron doce cestas.'},
    {'s': 'Pablo escribió la epístola a los Romanos.', 'v': true, 'ref': 'Romanos 1:1', 'exp': 'El apóstol Pablo dirigió esta carta a los creyentes de Roma.'},
    {'s': 'El libro de Hechos fue escrito por el apóstol Pedro.', 'v': false, 'ref': 'Hechos 1:1', 'exp': 'Hechos de los Apóstoles fue escrito por Lucas, dirigido a Teófilo.'},
    {'s': 'Rut era originaria de Moab.', 'v': true, 'ref': 'Rut 1:4', 'exp': 'Rut era una mujer moabita que acompañó a su suegra Noemí a Belén.'},
  ];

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
      await _showSummaryDialog(context, 'Verdadero o falso', _score, _pool.length, _watch.elapsed.inSeconds);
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
      appBar: AppBar(title: const Text('Verdadero o falso')),
      body: Padding(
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
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: _next,
                child: Text(_idx + 1 < _pool.length ? AppStrings.t('next') : AppStrings.t('finish')),
              ),
            ],
          ],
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
      await _showSummaryDialog(context, 'Adivina el libro', _score, _maxRounds, _watch.elapsed.inSeconds);
      if (mounted) Navigator.pop(context);
    } else {
      _nextRound();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalettes.current();
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (_loading || _target == null) return Scaffold(appBar: AppBar(title: const Text('Adivina el libro')), body: const Center(child: CircularProgressIndicator()));

    final t = _target!;
    final clues = [
      'Testamento: ${t.isOld ? 'Antiguo Testamento' : 'Nuevo Testamento'}',
      'Cantidad de capítulos: ${t.chapters}',
      'Posición en el canon bíblico: libro #${t.order} de 66',
      'Inicial del libro: "${t.name[0]}"',
    ];

    return Scaffold(
      backgroundColor: dark ? pal.scaffoldDark : pal.scaffoldLight,
      appBar: AppBar(title: const Text('Adivina el libro')),
      body: Padding(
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
                    TextButton(onPressed: () => setState(() => _clueCount++), child: const Text('Ver otra pista')),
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
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: _advance,
                child: Text(_round < _maxRounds ? AppStrings.t('next') : 'Finalizar'),
              ),
            ],
          ],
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

  static const List<Map<String, Object>> _characters = [
    {
      'name': 'Noé',
      'opts': ['Noé', 'Abraham', 'Moisés', 'Lot'],
      'clues': ['Fui llamado por Dios para construir un arca.', 'Mi familia entró conmigo en el arca.', 'Sobreviví al diluvio y vi el arco iris como señal del pacto.'],
      'ref': 'Génesis 6-9',
      'exp': 'Noé halló gracia ante los ojos de Jehová y construyó el arca.',
    },
    {
      'name': 'Moisés',
      'opts': ['Moisés', 'Josué', 'Aarón', 'Elías'],
      'clues': ['Fui puesto en una arquilla de juncos en el río.', 'Vi una zarza que ardía sin consumirse.', 'Guié a Israel fuera de Egipto y recibí la ley en el Sinaí.'],
      'ref': 'Éxodo 2-20',
      'exp': 'Dios llamó a Moisés para liberar al pueblo de Israel.',
    },
    {
      'name': 'David',
      'opts': ['David', 'Saúl', 'Salomón', 'Jonatán'],
      'clues': ['Cuidaba las ovejas de mi padre en Belén.', 'Tocaba el arpa y derroté a un gigante con una honda.', 'Fui rey de Israel y escribí muchos salmos.'],
      'ref': '1 Samuel 16-17',
      'exp': 'David fue ungido por Samuel y llegó a ser rey de Israel.',
    },
    {
      'name': 'Daniel',
      'opts': ['Daniel', 'José', 'Ezequiel', 'Jeremías'],
      'clues': ['Fui llevado cautivo a Babilonia siendo joven.', 'Interpreté sueños e inscripciones reales.', 'Oraba tres veces al día y fui librado del foso de los leones.'],
      'ref': 'Daniel 1-6',
      'exp': 'Dios protegió a Daniel por su fidelidad.',
    },
    {
      'name': 'Ester',
      'opts': ['Ester', 'Rut', 'Débora', 'María'],
      'clues': ['Fui criada por mi primo Mardoqueo.', 'Llegué a ser reina en Susa.', 'Arriesgué mi vida ante el rey para salvar a mi pueblo.'],
      'ref': 'Ester 2-7',
      'exp': 'La reina Ester intercedió por el pueblo judío.',
    },
    {
      'name': 'Pablo',
      'opts': ['Pablo', 'Pedro', 'Bernabé', 'Esteban'],
      'clues': ['Antes de mi conversión perseguía a la iglesia.', 'Tuve un encuentro con Jesús camino a Damasco.', 'Escribí muchas epístolas y viajé como apóstol a los gentiles.'],
      'ref': 'Hechos 9',
      'exp': 'Saulo de Tarso se convirtió en el apóstol Pablo.',
    },
  ];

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
      await _showSummaryDialog(context, '¿Quién soy?', _score, _pool.length * 3, _watch.elapsed.inSeconds);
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
      appBar: AppBar(title: const Text('¿Quién soy?')),
      body: Padding(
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
                    Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('Pista ${i + 1}: ${clues[i]}', style: const TextStyle(fontSize: 15.5, fontFamily: 'SerifBible'))),
                  if (!_answered && _cluesShown < clues.length)
                    TextButton.icon(
                      onPressed: () => setState(() => _cluesShown++),
                      icon: const Icon(Icons.lightbulb_outline_rounded),
                      label: const Text('Mostrar siguiente pista'),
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
              Text('Referencia: ${c['ref']}', style: TextStyle(color: pal.button, fontWeight: FontWeight.w700)),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: pal.accent, foregroundColor: pal.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: _next,
                child: Text(_idx + 1 < _pool.length ? AppStrings.t('next') : 'Finalizar'),
              ),
            ],
          ],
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
      title: Text('$title — Resultado'),
      content: Text('Puntaje: $score / $total ($pct%)\nTiempo: ${secs}s\n\nTu puntuación y récord se han guardado localmente.'),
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
