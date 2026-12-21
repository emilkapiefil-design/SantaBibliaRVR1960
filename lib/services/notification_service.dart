import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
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
  bool _tzInitialized = false;

  static const String _channelId = 'daily_verses';
  static const String _channelName = 'Versículos Diarios';
  static const String _channelDesc = 'Versículo de la mañana, tarde y noche';

  // iOS allows at most 64 pending local notifications per app.
  // We schedule a rolling 14-day window (max 14 * 3 = 42 notifications).
  static const int _iosWindowDays = 14;
  static const int _iosIdBase = 3000;
  static const int _iosIdCount = 60;

  bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  void _ensureTimeZones() {
    if (_tzInitialized) return;
    tz_data.initializeTimeZones();
    _tzInitialized = true;
  }

  static int currentSlotFor(DateTime now) {
    if (now.hour < 13) return 0;
    if (now.hour < 19) return 1;
    return 2;
  }

  static int slotHour(int slot) {
    if (slot == 0) return 8;
    if (slot == 1) return 13;
    return 19;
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
    return switch (AppState.instance.uiLanguage) {
      'en' => (
          folder: 'genesis',
          bookName: 'Genesis',
          chapter: 1,
          verse: 1,
          text: 'In the beginning God created the heaven and the earth.',
        ),
      'pt' => (
          folder: 'genesis',
          bookName: 'Gênesis',
          chapter: 1,
          verse: 1,
          text: 'No princípio criou Deus os céus e a terra.',
        ),
      'fr' => (
          folder: 'genesis',
          bookName: 'Genèse',
          chapter: 1,
          verse: 1,
          text: 'Dieu, au commencement, créa les cieux et la terre;',
        ),
      _ => (
          folder: 'genesis',
          bookName: 'Génesis',
          chapter: 1,
          verse: 1,
          text: 'En el principio creó Dios los cielos y la tierra.',
        ),
    };
  }

  Future<void> init() async {
    if (_initialized) return;
    if (_isAndroid) {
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
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
    );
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

    if (_isAndroid) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl != null) {
        await androidImpl.requestNotificationsPermission();
        try {
          await androidImpl.requestExactAlarmsPermission();
        } catch (_) {}
      }
    } else if (_isIOS) {
      _ensureTimeZones();
      final iosImpl = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      if (iosImpl != null) {
        try {
          await iosImpl.requestPermissions(alert: true, badge: true, sound: true);
        } catch (_) {}
      }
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
    if (!_isAndroid) return;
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
    if (_isAndroid) {
      try {
        await _nativeChannel.invokeMethod('rescheduleAll');
      } catch (_) {}
    } else if (_isIOS) {
      await _rescheduleIosWindow();
    }
  }

  Future<void> refreshOnResume() async {
    if (!_initialized) return;
    if (_isAndroid) {
      await checkNativePendingVerse();
    } else if (_isIOS) {
      await _rescheduleIosWindow();
    }
  }

  Future<void> _rescheduleIosWindow() async {
    _ensureTimeZones();
    for (int i = 0; i < _iosIdCount; i++) {
      try {
        await _plugin.cancel(_iosIdBase + i);
      } catch (_) {}
    }

    final s = AppState.instance;
    final enabledSlots = <int>[
      if (s.notifMorning) 0,
      if (s.notifAfternoon) 1,
      if (s.notifNight) 2,
    ];
    if (enabledSlots.isEmpty) return;

    final now = DateTime.now();
    int scheduled = 0;
    for (int dayOffset = 0; dayOffset < _iosWindowDays && scheduled < _iosIdCount; dayOffset++) {
      final day = DateTime(now.year, now.month, now.day).add(Duration(days: dayOffset));
      for (final slot in enabledSlots) {
        if (scheduled >= _iosIdCount) break;
        final localTarget = DateTime(day.year, day.month, day.day, slotHour(slot));
        if (!localTarget.isAfter(now)) continue;

        final picked = await pickVerseFor(day, slot);
        final body = '“${picked.text}” — ${picked.bookName} ${picked.chapter}:${picked.verse}';
        final scheduledAt = tz.TZDateTime.from(localTarget.toUtc(), tz.UTC);
        final id = _iosIdBase + scheduled;
        scheduled++;

        try {
          await _plugin.zonedSchedule(
            id,
            _titleFor(slot),
            body,
            scheduledAt,
            const NotificationDetails(
              iOS: DarwinNotificationDetails(
                presentAlert: true,
                presentBadge: false,
                presentSound: true,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
            payload: '${picked.folder}|${picked.chapter}|${picked.verse}',
          );
        } catch (_) {}
      }
    }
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
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: true,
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
