# Plan de Compilación en Codemagic (desde Windows)

**Archivo CI:** [`codemagic.yaml`](codemagic.yaml)  
**Workflow:** `santa-biblia-ios`  
**Rama:** `ios-migration-clean`  
**Repositorio:** `https://github.com/emilkapiefil-design/SantaBibliaRVR1960.git`

---

## Paso 1 — Conectar el repositorio privado en Codemagic
1. Inicia sesión en https://codemagic.io con tu cuenta de GitHub.
2. Pulsa **Add application** → elige **GitHub** → selecciona **`emilkapiefil-design/SantaBibliaRVR1960`**.
3. Elige **Flutter App** y confirma la rama **`ios-migration-clean`**.
4. Codemagic detectará automáticamente `codemagic.yaml` en la raíz del repositorio.

## Paso 2 — Ejecutar la validación sin firma (`santa-biblia-ios`)
1. Selecciona el workflow **`Santa Biblia RVR1960 - iOS Unsigned Validation`**.
2. Pulsa **Start new build**.
3. El workflow ejecutará en una instancia **`mac_mini_m2`**:
   - `flutter pub get`
   - Generación limpia de `ios/` en carpeta temporal + `bash ios_config/apply_ios_overlay.sh`
   - `flutter precache --ios`, `flutter build ios --config-only --no-codesign` y `pod install --repo-update`
   - `flutter analyze` (guarda `build/ci_logs/flutter_analyze.log`)
   - `flutter test --reporter expanded` (guarda `build/ci_logs/flutter_test.log`)
   - `flutter build ios --release --no-codesign`

## Paso 3 — Revisar los artefactos y logs
Al terminar el build, descarga desde la pestaña **Artifacts**:
- `build/ci_logs/flutter_analyze.log` — verifica 0 errores de análisis estático.
- `build/ci_logs/flutter_test.log` — verifica que las 12 pruebas unitarias y 3 pruebas de widgets pasen.
- `Runner.app` (compilación sin firma).
- `/tmp/xcodebuild_logs/*.log` (si ocurre algún error de Xcode o CocoaPods).

> **Importante:** `Runner.app` generado con `--no-codesign` **NO puede instalarse directamente en un iPhone físico**. Solo valida compatibilidad de compilación.

## Paso 4 — Futuro workflow firmado (cuando decidas instalar en tu iPhone)
Sin subir nunca secretos a GitHub:
1. Registra el Bundle ID **`com.santabiblia.rvr1960`** en Apple Developer.
2. Configura la clave de App Store Connect API o sube tu certificado `.p12` y perfil `.mobileprovision` dentro de **Codemagic → Team settings / Code signing identities**.
3. Crea el workflow `santa-biblia-ios-signed` en `codemagic.yaml` usando `flutter build ipa --release --export-options-plist=...`.
4. Instala el `.ipa` resultante en tu iPhone vía TestFlight o perfil Ad Hoc/Development registrado con el UDID de tu dispositivo.
