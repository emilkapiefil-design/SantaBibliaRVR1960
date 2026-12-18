# Compilación Android (APK) - Santa Biblia RVR1960

## Requisitos
- Flutter SDK (probado con Flutter 3.44.8 / Dart 3.12.2 en este entorno).
- Android SDK + platform-tools (adb).
- Java/JDK compatible con Gradle de Flutter.

## Comandos (desde la raíz del proyecto)
```powershell
cd "C:\Users\Francisco\Desktop\RV1960-JSON-master"
& "C:\Users\Francisco\develop\flutter\bin\flutter.bat" pub get
& "C:\Users\Francisco\develop\flutter\bin\flutter.bat" analyze
& "C:\Users\Francisco\develop\flutter\bin\flutter.bat" build apk --debug
& "C:\Users\Francisco\develop\flutter\bin\flutter.bat" build apk --release
```

## Salidas generadas por Flutter
- Debug: `build\app\outputs\flutter-apk\app-debug.apk`
- Release: `build\app\outputs\flutter-apk\app-release.apk`

## Copia a carpeta de entregas
```powershell
New-Item -ItemType Directory -Force -Path releases | Out-Null
Copy-Item "build\app\outputs\flutter-apk\app-debug.apk" "releases\SantaBiblia-RVR1960-debug.apk" -Force
Copy-Item "build\app\outputs\flutter-apk\app-release.apk" "releases\SantaBiblia-RVR1960-release.apk" -Force
```

## Firma (release)
- Este entorno no configuró keystore de producción propia. La build release usa la configuración de firma disponible en el proyecto (por defecto debug signing en plantilla Flutter si no se configura keystore release).
- **No se inventaron credenciales ni keystore.** Para distribución en tienda, configurar `key.properties` + keystore propio y actualizar `android/app/build.gradle.kts`.

## Instalación
```powershell
adb install -r "releases\SantaBiblia-RVR1960-debug.apk"
```

## Estado real de esta ejecución
- Ver sección `docs/TESTING_REPORT.md` / `docs/FINAL_REPORT.md` para el resultado real (éxito/fallo) de compilación y verificación en este entorno.
