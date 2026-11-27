#!/usr/bin/env bash
# Gera eldorado.apk. Requer: Node 18+, Java 17 e Android SDK (ANDROID_HOME). Sem SDK, use o GitHub Actions.
set -e
mkdir -p www
cp eldorado.html www/index.html
# three.js empacotado dentro do app (funciona offline)
curl -L -o www/three.min.js https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js
sed -i 's#https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js#three.min.js#' www/index.html
npm install
[ -d android ] || npx cap add android
M=android/app/src/main/AndroidManifest.xml
grep -q screenOrientation $M || sed -i 's#<activity#<activity android:screenOrientation="sensorLandscape"#' $M   # landscape
grep -q usesCleartextTraffic $M || sed -i 's#<application#<application android:usesCleartextTraffic="true"#' $M  # ws:// LAN
S=android/app/src/main/res/values/styles.xml
grep -q windowFullscreen $S || sed -i 's#<style name="AppTheme.NoActionBar"[^>]*>#&<item name="android:windowFullscreen">true</item>#' $S           # tela cheia
npx cap sync android
(cd android && ./gradlew assembleDebug)
cp android/app/build/outputs/apk/debug/app-debug.apk eldorado.apk
echo "Pronto: eldorado.apk"
