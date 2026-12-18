#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
sdk=${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}
tools=${BUILD_TOOLS_DIR:-$sdk/build-tools/35.0.0}
platform=${ANDROID_JAR:-$sdk/platforms/android-35/android.jar}
export PATH="$tools:$PATH"
mkdir -p out/classes
if [[ -n ${ECJ_JAR:-} ]]; then
  java -jar "$ECJ_JAR" -proc:none -8 -cp "$platform" -d out/classes Main.java
else
  javac --release 8 -cp "$platform" -d out/classes Main.java
fi
d8 --min-api 26 --output out out/classes/ru/nyarlat/cardcalc/Main.class
aapt2 compile --dir res -o out/res.zip
aapt2 link -I "$platform" --manifest AndroidManifest.xml -A assets -o out/raw.apk out/res.zip
python3 - <<'PY'
from zipfile import ZipFile
with ZipFile('out/raw.apk','a') as apk:
    apk.write('out/classes.dex','classes.dex')
PY
zipalign -f 4 out/raw.apk out/aligned.apk
keydir="${XDG_DATA_HOME:-$HOME/.local/share}/complex-durak"
mkdir -p "$keydir"
key="$keydir/debug.p12"
if [[ ! -f "$key" ]]; then
  (umask 077; keytool -genkeypair -keystore "$key" -alias debug -keyalg RSA \
    -storepass android -keypass android -validity 10000 -dname CN=Debug)
fi
apksigner sign --ks "$key" --ks-pass pass:android --out out/CardCalc-debug.apk out/aligned.apk
apksigner verify --verbose out/CardCalc-debug.apk
