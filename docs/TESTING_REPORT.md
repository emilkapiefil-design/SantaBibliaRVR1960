# Informe de Pruebas

- **Fecha:** 2026-12-18
- **Rama Git:** `feat/mejoras-santa-biblia-rvr1960`
- **Entorno:** Windows / Sandbox de ejecución.

## Pruebas ejecutadas en este entorno
- Verificación de respaldo Fase 0: **APROBADA** (`ORIG_FILES: 1297`, `ORIG_BYTES: 49991435`, `MATCH: True`).
- Verificación integral de los 4 conjuntos de datos bíblicos JSON (`RVR1960`, `KJV`, `PT_AA`, `FR_APEE`): **APROBADA** (66 libros y 1,189 capítulos en las 4 traducciones, 0 versículos vacíos, 0 capítulos faltantes).
- `flutter analyze`, `flutter test` (`test/app_test.dart`) y compilación APK (`flutter build apk --debug` / `--release`): **NO EJECUTADAS** en este entorno debido a restricción del sistema (`UnauthorizedAccessException: Acceso denegado` al invocar `C:\Users\Francisco\develop\flutter\bin\flutter.bat`).

## Comandos para verificación en la terminal del usuario
```powershell
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release
```
