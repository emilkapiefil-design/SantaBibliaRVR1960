# Informe de Voz y Audio TTS

## Capacidades implementadas (`lib/services/tts_service.dart` y `lib/screens/voice_settings_screen.dart`)
- Detección real mediante `flutter_tts` de motores TTS (`getEngines`, `getDefaultEngine`), idiomas (`getLanguages`) y voces (`getVoices`) del dispositivo Android.
- Indicación de si cada voz reporta requisito de red o uso offline.
- Controles persistentes: velocidad, tono (pitch), volumen, pausa entre versículos (ms), pausa entre capítulos (ms), lectura continua, reproducción en segundo plano y reanudar desde última posición.
- Lectura estricta: envía únicamente `verse.text` al motor TTS (sin pronunciar nombre de libro, capítulo ni número de versículo).
- Sincronización real mediante `setProgressHandler` para resaltar la palabra pronunciada y `autoScroll` en `ReaderScreen`.
- Botón **PROBAR VOZ** / **DETENER PRUEBA** en el idioma configurado sin alterar el progreso bíblico.
- Control de concurrencia mediante `_playbackToken` en `TtsService` para evitar transiciones duplicadas al pausar, detener o cambiar de versículo rápidamente.

## Evaluación técnica: Foreground Service y MediaSession
- Se evaluó `audio_service` frente a una implementación nativa en Kotlin (`ForegroundService` + `MediaSession` + `TextToSpeech`):
  - `audio_service` está orientado a reproductores de flujo continuo (`just_audio` / archivos de audio), no a colas de síntesis `TextToSpeech` por versículo con resaltado de palabra (`setProgressHandler`) provistas por `flutter_tts`.
  - Mantener `flutter_tts` conserva todas las voces reales del sistema y la sincronización palabra por palabra; una notificación multimedia persistente con pantalla bloqueada requeriría en el futuro un puente nativo Kotlin que envuelva `android.speech.tts.TextToSpeech` dentro de un `ForegroundService` con `MediaSessionCompat`.
- El control `Reproducción en segundo plano` regula si la app pausa al entrar en `AppLifecycleState.paused`, sujeto a las políticas de ahorro de energía de Android.
- La disponibilidad de voces offline depende exclusivamente de los paquetes de voz instalados en el dispositivo.
