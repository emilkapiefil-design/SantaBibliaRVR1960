#!/usr/bin/env bash
set -euo pipefail

# Applies versioned iOS configuration overrides onto a freshly generated `ios/` directory.
# Run on macOS (e.g., Codemagic) right after:
#   flutter create --platforms=ios --org com.santabiblia --project-name santa_biblia_rvr1960 .

BUNDLE_ID="com.santabiblia.rvr1960"
MIN_IOS="13.0"

if [ ! -d "ios/Runner" ]; then
  echo "ERROR: ios/Runner not found. Run 'flutter create --platforms=ios' first."
  exit 1
fi

echo "==> Copying ios_config/Info.plist -> ios/Runner/Info.plist"
cp ios_config/Info.plist ios/Runner/Info.plist

echo "==> Copying ios_config/AppDelegate.swift -> ios/Runner/AppDelegate.swift"
cp ios_config/AppDelegate.swift ios/Runner/AppDelegate.swift

echo "==> Copying ios_config/Podfile -> ios/Podfile"
cp ios_config/Podfile ios/Podfile

echo "==> Copying ios_config/Assets.xcassets/AppIcon.appiconset -> ios/Runner/Assets.xcassets/AppIcon.appiconset"
rm -rf ios/Runner/Assets.xcassets/AppIcon.appiconset
mkdir -p ios/Runner/Assets.xcassets
cp -R ios_config/Assets.xcassets/AppIcon.appiconset ios/Runner/Assets.xcassets/AppIcon.appiconset

PBXPROJ="ios/Runner.xcodeproj/project.pbxproj"
if [ -f "$PBXPROJ" ]; then
  echo "==> Patching Bundle Identifier ($BUNDLE_ID) and IPHONEOS_DEPLOYMENT_TARGET ($MIN_IOS) in $PBXPROJ"
  # Replace generated Runner bundle identifier with canonical com.santabiblia.rvr1960
  perl -i -pe "s/PRODUCT_BUNDLE_IDENTIFIER = com\\.santabiblia\\.santaBibliaRvr1960\\.RunnerTests;/PRODUCT_BUNDLE_IDENTIFIER = ${BUNDLE_ID}.RunnerTests;/g" "$PBXPROJ"
  perl -i -pe "s/PRODUCT_BUNDLE_IDENTIFIER = com\\.santabiblia\\.santaBibliaRvr1960;/PRODUCT_BUNDLE_IDENTIFIER = ${BUNDLE_ID};/g" "$PBXPROJ"
  perl -i -pe "s/PRODUCT_BUNDLE_IDENTIFIER = com\\.santabiblia\\.santa_biblia_rvr1960\\.RunnerTests;/PRODUCT_BUNDLE_IDENTIFIER = ${BUNDLE_ID}.RunnerTests;/g" "$PBXPROJ"
  perl -i -pe "s/PRODUCT_BUNDLE_IDENTIFIER = com\\.santabiblia\\.santa_biblia_rvr1960;/PRODUCT_BUNDLE_IDENTIFIER = ${BUNDLE_ID};/g" "$PBXPROJ"
  # Ensure deployment target >= 13.0 (required by shared_preferences_foundation >= 2.5.5)
  perl -i -pe "s/IPHONEOS_DEPLOYMENT_TARGET = (1[0-2])\\.[0-9]+;/IPHONEOS_DEPLOYMENT_TARGET = ${MIN_IOS};/g" "$PBXPROJ"
fi

echo "==> Verifying iOS overlay result"
grep -n "PRODUCT_BUNDLE_IDENTIFIER" "$PBXPROJ" || true
grep -n "IPHONEOS_DEPLOYMENT_TARGET" "$PBXPROJ" || true
ls -la ios/Runner/Assets.xcassets/AppIcon.appiconset | head -n 25
echo "==> iOS overlay applied successfully."
