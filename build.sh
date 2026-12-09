#!/usr/bin/env bash
# Manual (no-Gradle) APK build for BULGARI Tournament WebView app.
set -euo pipefail

export JAVA_HOME="${JAVA_HOME:-$HOME/workspace/tools/jdk}"
export PATH="$JAVA_HOME/bin:$PATH"
SDK="$HOME/workspace/tools/android-sdk"
BT="$SDK/build-tools/34.0.0"
ANDROID_JAR="$SDK/platforms/android-34/android.jar"

ROOT="$HOME/workspace/nealth-apk"
SRC="$ROOT/app-src"
BUILD="$ROOT/build-manual"
KEYSTORE="$ROOT/nealth.keystore"
KEY_ALIAS="nealth"
KEY_PASS="nealth123"   # also documented in README.md

rm -rf "$BUILD"
mkdir -p "$BUILD/classes" "$BUILD/gen" "$BUILD/dex"

echo "== 1. aapt2 compile resources =="
"$BT/aapt2" compile --dir "$SRC/res" -o "$BUILD/compiled-res.zip"

echo "== 2. aapt2 link (manifest + resources -> unsigned apk, generate R.java) =="
"$BT/aapt2" link \
    -o "$BUILD/app-unsigned.apk" \
    -I "$ANDROID_JAR" \
    --manifest "$SRC/AndroidManifest.xml" \
    --min-sdk-version 24 \
    --target-sdk-version 34 \
    --version-code 1 \
    --version-name 1.0 \
    --java "$BUILD/gen" \
    "$BUILD/compiled-res.zip"

echo "== 3. javac =="
find "$SRC/src" "$BUILD/gen" -name '*.java' > "$BUILD/sources.txt"
javac -source 8 -target 8 \
    -cp "$ANDROID_JAR" -d "$BUILD/classes" @"$BUILD/sources.txt"

echo "== 4. d8 -> classes.dex =="
"$BT/d8" --release --min-api 24 \
    --lib "$ANDROID_JAR" \
    --output "$BUILD/dex" \
    $(find "$BUILD/classes" -name '*.class')

echo "== 5. add dex into apk =="
cd "$BUILD/dex"
zip -q "$BUILD/app-unsigned.apk" classes.dex
cd "$ROOT"

echo "== 6. keystore (created once, reused on rebuilds) =="
if [ ! -f "$KEYSTORE" ]; then
    keytool -genkeypair -v \
        -keystore "$KEYSTORE" \
        -alias "$KEY_ALIAS" \
        -keyalg RSA -keysize 2048 -validity 10000 \
        -storepass "$KEY_PASS" -keypass "$KEY_PASS" \
        -dname "CN=NEALTH, OU=Apps, O=NEALTH, L=India, ST=India, C=IN"
fi

echo "== 7. zipalign =="
"$BT/zipalign" -f -p 4 "$BUILD/app-unsigned.apk" "$BUILD/app-aligned.apk"

echo "== 8. sign =="
"$BT/apksigner" sign \
    --ks "$KEYSTORE" \
    --ks-key-alias "$KEY_ALIAS" \
    --ks-pass "pass:$KEY_PASS" \
    --key-pass "pass:$KEY_PASS" \
    --out "$ROOT/NEALTH.apk" \
    "$BUILD/app-aligned.apk"

echo "== 9. verify =="
"$BT/apksigner" verify --print-certs "$ROOT/NEALTH.apk"
"$BT/aapt2" dump badging "$ROOT/NEALTH.apk" | head -5
ls -la "$ROOT/NEALTH.apk"
echo "BUILD OK"
