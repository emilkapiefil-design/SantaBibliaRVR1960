# Informe de Voz y Audio TTS

## Capacidades implementadas (`lib/services/tts_service.dart` y `lib/screens/voice_settings_screen.dart`)
- Detección real mediante `flutter_tts` de motores TTS (`getEngines`, `getDefaultEngine`), idiomas (`getLanguages`) y voces (`getVoices`) del dispositivo Android.
- Indicación de si cada voz reporta requisito de red o uso offline.
- Controles persistentes: velocidad, tono (pitch), volumen, pausa entre versículos (ms), pausa entre capítulos (ms), lectura continua, reproducción en segundo plano y reanudar desde última posición.
- Lectura estricta: envía únicamente `verse.text` al motor TTS (sin pronunciar nombre de libro, capítulo ni número de versículo).
- Sincronización real mediante `setProgressHandler` para resaltar la palabra pronunciada y `autoScroll` en `ReaderScreen`.
- Botón **PROBAR VOZ** / **DETENER PRUEBA** en el idioma configurado sin alterar el progreso bíblico.

## Limitaciones técnicas conocidas
- `flutter_tts` no provee por sí solo un servicio nativo de notificación multimedia Android (`MediaSession` / `ForegroundService`) cuando el usuario apaga la pantalla; el control `Reproducción en segundo plano` controla si la app pausa o intenta continuar al pasar a `AppLifecycleState.paused`, sujeto a las políticas de ahorro de batería del sistema Android.
- La disponibilidad de voces offline depende exclusivamente de los paquetes de voz instalados en el dispositivo.
