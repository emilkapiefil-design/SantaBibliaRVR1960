# Informe de Pruebas

- **Fecha:** 17/12/2026
- **Proyecto:** `C:\Users\Francisco\Desktop\RV1960-JSON-master`
- **Dispositivo disponible:** TECNO BF7, id `1047537361002578`, Android 12 (API 31), `android-arm64`

## Resultados reales ejecutados en este entorno

| Prueba | Comando / método | Resultado | Estado |
|---|---|---|---|
| Análisis estático | `flutter analyze` | `No issues found!` | PROBADO |
| Corrección ortográfica | Escaneo de codepoints en `lib/` | 12 palabras con mojibake reparadas en `home_screen.dart`; sin coincidencias de `C3` doble-codificado en el proyecto | PROBADO |
| Escape de texto | Inspección hexadecimal | `Juegos\nBíblicos` usa el escape Dart correcto (antes tenía `\\n` literal) | PROBADO |
| Logo genérico | Búsqueda de `flutter_dash` | Eliminado del Inicio | PROBADO |
| Tipografía serif | `pubspec.yaml` + 32 sustituciones `SerifBible` | Libre Baskerville (OFL) empaquetada con licencia | PROBADO |
| Integridad bíblica | Conteo de `assets/bible/` | 66 libros, 1.189 archivos de capítulo | VERIFICADO |
| Contenido TTS | Revisión de `lib/services/tts_service.dart` | `await _tts.speak(v.text)`; sin libro/capítulo/número; pausas entre versículos y lectura continua | VERIFICADO en código |
| Juegos | Revisión de `lib/screens/games_screen.dart` | 5 juegos (Quiz, Completa, V/F, Adivina libro, ¿Quién soy?), dificultad, récords, historial y estadísticas | VERIFICADO en código |
| Icono Android | `android/app/src/main/res/` | Recursos adaptativos propios y `application-label` correcto en el manifiesto | VERIFICADO |
| Compilación debug | `flutter build apk --debug` | En ejecución / ver resultado final en `FINAL_REPORT.md` | EN CURSO |
| Compilación release | `flutter build apk --release` | Pendiente de la compilación debug | PENDIENTE |
| Instalación en dispositivo | `adb install -r` | Pendiente de APK final | PENDIENTE |
| Prueba visual frente a referencias | Capturas en dispositivo | Pendiente | PENDIENTE |
| Prueba auditiva TTS | Escucha humana en TECNO BF7 | Pendiente (la automatización no puede verificar audio) | PENDIENTE |
| Modo avión / offline | Prueba en dispositivo sin red | Pendiente | PENDIENTE |

## Notas

- Los estados `VERIFICADO en código` no sustituyen a la prueba en dispositivo.
- El audio real y la apariencia del icono en el launcher requieren verificación humana.
- Las imágenes de referencia facilitadas por el usuario se analizaron por OCR y muestreo de píxeles; el detalle está en `docs/UI_REFERENCE_AND_ORTHOGRAPHY.md`.
