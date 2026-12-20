import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'app_state.dart';
import 'bible_service.dart';

class VerseTarget {
  final String folder;
  final int chapter;
  final int verse;
  const VerseTarget({required this.folder, required this.chapter, required this.verse});
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const MethodChannel _nativeChannel = MethodChannel('com.santabiblia.rvr1960/verse_alarms');
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final ValueNotifier<VerseTarget?> pendingVerseNotifier = ValueNotifier<VerseTarget?>(null);
  bool _initialized = false;

  static const String _channelId = 'daily_verses';
  static const String _channelName = 'Versículos Diarios';
  static const String _channelDesc = 'Versículo de la mañana, tarde y noche';

  static const List<List<Object>> versePool = [
    ['jeremias', 29, 11],
    ['juan', 3, 16],
    ['salmos', 23, 1],
    ['filipenses', 4, 13],
    ['romanos', 8, 28],
    ['isaias', 41, 10],
    ['proverbios', 3, 5],
    ['salmos', 119, 105],
    ['mateo', 11, 28],
    ['josue', 1, 9],
    ['salmos', 46, 1],
    ['romanos', 12, 2],
    ['isaias', 40, 31],
    ['hebreos', 11, 1],
    ['1-corintios', 13, 4],
    ['salmos', 91, 1],
    ['mateo', 6, 33],
    ['juan', 14, 6],
    ['proverbios', 18, 10],
    ['salmos', 27, 1],
    ['romanos', 5, 8],
    ['2-timoteo', 1, 7],
    ['salmos', 37, 5],
    ['galatas', 5, 22],
    ['efesios', 2, 8],
    ['salmos', 121, 1],
    ['juan', 8, 12],
    ['1-pedro', 5, 7],
    ['salmos', 34, 8],
    ['colosenses', 3, 23],
    ['hebreos', 13, 8],
  ];

  static int currentSlotFor(DateTime now) {
    if (now.hour < 13) return 0;
    if (now.hour < 19) return 1;
    return 2;
  }

  static int verseHashFor(DateTime now, int slot, int deviceSeed) {
    final dateCode = now.year * 10000 + now.month * 100 + now.day;
    return ((dateCode * 31 + slot * 97 + deviceSeed * 7919) & 0x7FFFFFFF);
  }

  static Future<({String folder, String bookName, int chapter, int verse, String text})> pickVerseFor(
    DateTime now,
    int slot,
  ) async {
    final seed = AppState.instance.deviceVerseSeed;
    final hash = verseHashFor(now, slot, seed);
    try {
      final books = await BibleService.instance.loadBooks();
      final book = books[hash % books.length];
      final chapter = 1 + ((hash ~/ 67) % book.chapters);
      final chData = await BibleService.instance.loadChapter(book.folder, chapter);
      if (chData.verses.isNotEmpty) {
        final v = chData.verses[(hash ~/ 997) % chData.verses.length];
        return (
          folder: book.folder,
          bookName: book.name,
          chapter: chapter,
          verse: v.number,
          text: v.text,
        );
      }
    } catch (_) {}
    return (
      folder: 'genesis',
      bookName: 'Génesis',
      chapter: 1,
      verse: 1,
      text: 'En el principio creó Dios los cielos y la tierra.',
    );
  }

  Future<void> init() async {
    if (_initialized) return;
    _nativeChannel.setMethodCallHandler((call) async {
      if (call.method == 'openVerse' && call.arguments is Map) {
        final m = Map<String, dynamic>.from(call.arguments as Map);
        final folder = m['folder'] as String?;
        final chapter = (m['chapter'] as num?)?.toInt();
        final verse = (m['verse'] as num?)?.toInt();
        if (folder != null && chapter != null && verse != null) {
          pendingVerseNotifier.value = VerseTarget(folder: folder, chapter: chapter, verse: verse);
        }
      }
    });

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (resp) {
        _handlePayload(resp.payload);
      },
    );

    try {
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
        _handlePayload(launchDetails.notificationResponse?.payload);
      }
    } catch (_) {}

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      await androidImpl.requestNotificationsPermission();
      try {
        await androidImpl.requestExactAlarmsPermission();
      } catch (_) {}
    }
    _initialized = true;
    await checkNativePendingVerse();
    await rescheduleAll();
  }

  void _handlePayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    final parts = payload.split('|');
    if (parts.length == 3) {
      final ch = int.tryParse(parts[1]);
      final vs = int.tryParse(parts[2]);
      if (ch != null && vs != null) {
        pendingVerseNotifier.value = VerseTarget(folder: parts[0], chapter: ch, verse: vs);
      }
    }
  }

  Future<void> checkNativePendingVerse() async {
    try {
      final res = await _nativeChannel.invokeMethod('consumePendingVerse');
      if (res is Map) {
        final m = Map<String, dynamic>.from(res);
        final folder = m['folder'] as String?;
        final chapter = (m['chapter'] as num?)?.toInt();
        final verse = (m['verse'] as num?)?.toInt();
        if (folder != null && chapter != null && verse != null) {
          pendingVerseNotifier.value = VerseTarget(folder: folder, chapter: chapter, verse: verse);
        }
      }
    } catch (_) {}
  }

  VerseTarget? consumePendingVerse() {
    final v = pendingVerseNotifier.value;
    pendingVerseNotifier.value = null;
    return v;
  }

  Future<void> rescheduleAll() async {
    if (!_initialized) return;
    try {
      await _nativeChannel.invokeMethod('rescheduleAll');
    } catch (_) {}
  }

  String _titleFor(int slot) {
    final lang = AppState.instance.uiLanguage;
    return switch (lang) {
      'en' => switch (slot) {
          0 => 'Verse of the Day',
          1 => 'Afternoon Verse',
          _ => 'Evening Verse',
        },
      'pt' => switch (slot) {
          0 => 'Versículo do Dia',
          1 => 'Versículo da Tarde',
          _ => 'Versículo da Noite',
        },
      'fr' => switch (slot) {
          0 => 'Verset du Jour',
          1 => 'Verset de l’Après-midi',
          _ => 'Verset du Soir',
        },
      _ => switch (slot) {
          0 => 'Versículo del Día',
          1 => 'Versículo de la Tarde',
          _ => 'Versículo de la Noche',
        },
    };
  }

  Future<void> showTestNow() async {
    if (!_initialized) await init();
    final slot = currentSlotFor(DateTime.now());
    final picked = await pickVerseFor(DateTime.now(), slot);
    final body = '“${picked.text}” — ${picked.bookName} ${picked.chapter}:${picked.verse}';
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
      ),
    );
    await _plugin.show(
      999,
      _titleFor(slot),
      body,
      details,
      payload: '${picked.folder}|${picked.chapter}|${picked.verse}',
    );
  }
}
