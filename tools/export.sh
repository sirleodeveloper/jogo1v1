#!/bin/sh
# tools/export.sh apk   -> build/um-golpe.apk (precisa de KEYSTORE e KEYSTORE_PASS)
# tools/export.sh pack  -> build/pack.pck (conteudo do jogo, para a atualizacao direta)
set -e
cd "$(dirname "$0")/.."
mkdir -p build
if [ "$1" = apk ]; then
  export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$KEYSTORE" GODOT_ANDROID_KEYSTORE_RELEASE_USER=umgolpe GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$KEYSTORE_PASS"
  godot --headless --export-release Android build/um-golpe.apk </dev/null
else
  godot --headless --export-pack Android build/pack.pck </dev/null
  "${PY:-python3}" tools/slim.py build/pack.pck # precisa do pip brotli
fi
