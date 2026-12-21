# Estado de Compatibilidad — Santa Biblia RVR1960

**Fecha:** 20 de diciembre de 2026  
**Rama:** `ios-migration-clean`

| Área | Estado | Evidencia |
|---|---|---|
| **Android** | Preparado / sin regresiones estáticas *(compilación pendiente)* | `android/app/build.gradle.kts` con carga segura de `key.properties`; `VerseAlarmReceiver.kt` usa `goAsync()` + `.trimStart('\uFEFF')`; canal nativo intacto. Pendiente ejecutar `flutter build apk` en entorno con Flutter. |
| **iOS** | Preparado para validación remota *(compilación pendiente)* | Overlay `ios_config/` (`Info.plist`, `AppDelegate.swift`, `Podfile` iOS 13.0, 15 PNGs opacos sin alfa, `apply_ios_overlay.sh`). Pendiente compilar en Codemagic (`santa-biblia-ios`). |
| **Datos bíblicos** | **Verificado** | 66 libros, 1,189 capítulos en las 4 traducciones (`RVR1960`, `KJV`, `PT_AA`, `FR_APEE`), 0 vacíos, 0 faltantes. Nombres en francés mapeados 66/66 para `APEE`. |
| **TTS (Audio)** | Adaptado *(prueba en dispositivo pendiente)* | Control de concurrencia `_playbackToken`, `AVAudioSession` (`.playback` + `.allowBluetoothA2DP`) y UI específica para iOS (`AVSpeechSynthesizer`). |
| **Notificaciones** | Adaptado *(prueba en dispositivo pendiente)* | Android: `AlarmManager` + `VerseAlarmReceiver.kt`. iOS: `zonedSchedule` con ventana móvil de 14 días (≤ 42 pendientes vs límite de 64), permisos Darwin y deep-link por `payload`. |
| **Offline** | **Verificado (estructura y datos)** | 100% de assets JSON, fuentes e imágenes empaquetados localmente; persistencia vía `shared_preferences` (`NSUserDefaults` en iOS). |
| **Pruebas automatizadas** | Escritas *(ejecución pendiente en CI)* | `test/app_test.dart` (12 unit tests) y `test/widget_test.dart` (3 widget tests). Pendiente `flutter test` en Codemagic. |
| **GitHub** | **Sincronizado y verificado** | Remoto `origin` (`SantaBibliaRVR1960`), ramas limpias `main` e `ios-migration-clean`, **0 APK/AAB/secretos**. |
| **Codemagic** | **Workflow listo** *(ejecución remota pendiente)* | `codemagic.yaml` (`santa-biblia-ios`) validado estáticamente para `mac_mini_m2` con `--no-codesign` y logs como artefactos. |
| **Documentación** | **Completa** | `README.md`, `GUIA_ADAPTACION_IOS.md`, `PLAN_DE_COMPILACION_CODEMAGIC.md`, `REGISTRO_DE_CAMBIOS.md`, `INFORME_DE_PRUEBAS.md`, `ESTADO_DE_COMPATIBILIDAD.md` + archivos legales (`COPYRIGHT.md`, `LICENSE`, `THIRD_PARTY_LICENSES.md`, `REGISTRO_ONDA.md`). |
| **Licencias / Legal** | **Pendiente revisión antes de publicar** | Propiedad del software original documentada; distribución pública de `RVR1960` (y verificación de `PT_AA` / `FR_APEE`) sigue pendiente antes de subir a tiendas. |
