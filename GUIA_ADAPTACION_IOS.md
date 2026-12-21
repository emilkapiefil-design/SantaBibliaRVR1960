# Guía de Adaptación a iOS — Santa Biblia RVR1960

**Rama de trabajo:** `ios-migration-clean`  
**Repositorio:** `https://github.com/emilkapiefil-design/SantaBibliaRVR1960.git`  
**Bundle Identifier:** `com.santabiblia.rvr1960`  
**Deployment Target mínimo:** `iOS 13.0` (requerido por `shared_preferences_foundation >= 2.5.5`)

---

## 1. Estado inicial del proyecto
- La aplicación existía únicamente para **Android** (no había carpeta `ios/` ni `codemagic.yaml`).
- La rama histórica `feat/mejoras-santa-biblia-rvr1960` contenía 2 archivos APK compilados en `d2a5c5e` (`150.5 MiB` y `51.9 MiB`), incompatibles con el límite de 100 MB de GitHub.
- Se creó la rama limpia **`ios-migration-clean`** desde `main` (`38d9612`), reaplicando únicamente código, recursos, configuración y documentación (**0 archivos APK/AAB** en su historial).

## 2. Arquitectura iOS elegida (`ios_config/`)
Como el desarrollo se realiza desde Windows sin macOS ni Xcode:
- Se versiona la carpeta [`ios_config/`](ios_config/) con todos los archivos fuente críticos de iOS (`Info.plist`, `AppDelegate.swift`, `Podfile`, `Assets.xcassets/AppIcon.appiconset` con 15 PNGs opacos `Format24bppRgb`, y `apply_ios_overlay.sh`).
- En macOS/Codemagic, `codemagic.yaml` ejecuta `flutter create --platforms=ios` dentro de un **directorio temporal (`mktemp -d`)**, copia `ios/` y aplica `ios_config/apply_ios_overlay.sh`. Esto garantiza un `Runner.xcodeproj/project.pbxproj` y `Runner.xcworkspace` 100% válidos para la versión real de Flutter/Xcode instalada.

## 3. Cambios principales de compatibilidad iOS
1. **SDK estable (`pubspec.yaml`):** `sdk: '>=3.12.0 <4.0.0'` y `flutter: '>=3.44.0'`.
2. **TTS (`lib/services/tts_service.dart` y `lib/screens/voice_settings_screen.dart`):**
   - `setSharedInstance(true)` y `setIosAudioCategory(.playback, [.allowBluetooth, .allowBluetoothA2DP, .mixWithOthers, .duckOthers], .voicePrompt)`.
   - `getEngines`, `getDefaultEngine` y `setEngine` restringidos a Android; en iOS se usa `AVSpeechSynthesizer`.
   - Control de concurrencia mediante `_playbackToken`.
3. **Notificaciones (`lib/services/notification_service.dart`):**
   - `DarwinInitializationSettings` y `DarwinNotificationDetails`.
   - Permisos solicitados vía `IOSFlutterLocalNotificationsPlugin.requestPermissions(alert: true, badge: true, sound: true)`.
   - Ventana móvil de **14 días × 3 horarios = máx. 42 notificaciones pendientes** usando `zonedSchedule` + `timezone` (respetando el límite duro de 64 de iOS) y `localTarget.toUtc()`.
   - Renovación automática al reanudar la app (`HomeScreen.didChangeAppLifecycleState` → `refreshOnResume()`).
   - El `MethodChannel` nativo queda restringido exclusivamente a Android.
4. **Compartir (`favorites_screen.dart`, `share_screen.dart`):**
   - Se pasa `sharePositionOrigin` a `Share.share(...)` para evitar excepciones de popover en iPad.
5. **UI / Safe Areas / Accesibilidad (`games_screen.dart`, `home_screen.dart`, `reader_screen.dart`):**
   - Los 5 minijuegos usan `SafeArea(top: false)` + `SingleChildScrollView` (sin `Spacer()`).
   - `AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light)` para contraste de barra de estado en iPhone.
   - `tooltip` localizados en botones de ícono para VoiceOver/TalkBack.
6. **Datos bíblicos y localización:**
   - 66 nombres de libros en francés mapeados en `BibleService` para `fr_apee` (y en `VerseAlarmReceiver.kt`).
   - Normalización de diacríticos `es`/`pt`/`fr` ampliada en `SearchService.normalize()` y aplicada en búsquedas locales.
   - Regex Unicode `\p{L}` en `CompleteVerseGameScreen`.

## 4. Diferencias importantes entre Android e iOS
| Área | Android | iOS |
|---|---|---|
| Notificaciones diarias | `AlarmManager` + `VerseAlarmReceiver.kt` (dinámico sin límite) | `zonedSchedule` ventana móvil de 14 días (≤ 42 / límite Apple 64) |
| Motor TTS | Selección múltiple (`getEngines`/`setEngine`) | Motor único nativo `AVSpeechSynthesizer` |
| Audio en segundo plano | Sujeto a ahorro de batería (sin `ForegroundService` aún) | Requiere `UIBackgroundModes: audio` + `AVAudioSession.playback` |
| Interruptor físico de silencio | N/A | Ignorado gracias a categoría `.playback` |
| Firma de instalación | Keystore local (`android/key.properties`) | Apple Developer Team ID + Certificado + Provisioning Profile |

## 5. Requisitos exclusivos de Apple / Xcode (NO configurados todavía)
Para instalar en un **iPhone físico** (más allá de la validación `--no-codesign`) se necesitará:
1. Cuenta **Apple Developer** (gratuita solo para Xcode local en Mac o de pago para Codemagic/Ad Hoc/TestFlight/App Store).
2. **Team ID** de Apple.
3. **Certificado de firma** (`.p12` / App Store Connect API Key) cargado en Codemagic — **nunca** en GitHub.
4. **Provisioning Profile** para el Bundle ID `com.santabiblia.rvr1960`.
5. **UDID del iPhone** (si se usa instalación Development / Ad Hoc).
6. Verificación visual final en `Xcode > Signing & Capabilities` de `Background Modes → Audio, AirPlay, and Picture in Picture`.

## 6. Nota sobre derechos de distribución
- La distribución pública de **RVR1960** requiere verificar/obtener autorización de Sociedades Bíblicas Unidas (véase [`COPYRIGHT.md`](COPYRIGHT.md) y [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md)).
- También se recomienda verificar formalmente las condiciones de `PT_AA` y `FR_APEE` antes de publicar en App Store o Google Play.
