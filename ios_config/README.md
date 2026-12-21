# Configuración iOS (Overlay para Codemagic / macOS)

Esta carpeta almacena los archivos fuente de configuración iOS versionados para **Santa Biblia RVR1960** (`com.santabiblia.rvr1960`) cuando el proyecto se mantiene desde Windows sin Xcode ni macOS.

## Por qué usamos un overlay (`ios_config/`)

- Crear manualmente `ios/Runner.xcodeproj/project.pbxproj` desde Windows puede introducir UUIDs o referencias inválidas para Xcode.
- En Codemagic (macOS), `flutter create --platforms=ios --org com.santabiblia --project-name santa_biblia_rvr1960 .` genera un proyecto Xcode 100% válido para la versión exacta de Flutter/Xcode instalada.
- Acto seguido, `bash ios_config/apply_ios_overlay.sh` aplica estos archivos probados y fija:
  - **Bundle Identifier:** `com.santabiblia.rvr1960`
  - **Deployment Target mínimo:** `iOS 13.0` (requerido por `shared_preferences_foundation >= 2.5.5`)
  - **Nombre visible:** `Santa Biblia RVR1960`
  - **Localizaciones:** `es`, `en`, `pt`, `fr`
  - **Modo en segundo plano:** `audio` (reproducción TTS)
  - **Notificaciones:** `UNUserNotificationCenterDelegate` + `setPluginRegistrantCallback`
  - **Íconos (`AppIcon.appiconset`):** PNGs opacos (`Format24bppRgb`, sin canal alfa) derivados del ícono del proyecto Android.

## Contenido

- `Info.plist` — metadatos, orientaciones, localización, `UIBackgroundModes: audio` e `ITSAppUsesNonExemptEncryption: false`.
- `AppDelegate.swift` — `AVAudioSession` y soporte `flutter_local_notifications`.
- `Podfile` — `platform :ios, '13.0'` y `post_install` de Flutter/CocoaPods.
- `Assets.xcassets/AppIcon.appiconset/` — juego completo de íconos iPhone/iPad/Marketing (1024×1024).
- `apply_ios_overlay.sh` — script ejecutado en macOS/Codemagic tras `flutter create --platforms=ios`.

## Configuración pendiente exclusiva de Apple / Xcode (no inventada)

Cuando quieras instalar la app en un iPhone real (más allá de la compilación `--no-codesign`):
- **Apple Team ID** (cuenta Apple Developer).
- **Certificado de firma** (Development o Distribution).
- **Provisioning Profile** asociado al Bundle ID `com.santabiblia.rvr1960`.
- **UDID del iPhone** (si se instala vía perfil Development / Ad Hoc).
- En **Xcode > Signing & Capabilities**, verificar que `Background Modes → Audio, AirPlay, and Picture in Picture` esté activo (corresponde a `UIBackgroundModes: audio` en `Info.plist`).
