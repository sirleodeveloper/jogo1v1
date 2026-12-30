#!/bin/sh
# template.sh <pasta java/lib/libs/release> <android_release.apk original> <novo.apk>
set -e
w=$(mktemp -d); cp "$2" "$w/t.apk"; mkdir -p "$w/lib"
for a in arm64-v8a armeabi-v7a; do mkdir -p "$w/lib/$a"; cp "$1/$a/libgodot_android.so" "$1/$a/libc++_shared.so" "$w/lib/$a/"; done
(cd "$w" && zip -q -0 t.apk lib/*/*.so)
cp "$w/t.apk" "$3"; rm -r "$w"
