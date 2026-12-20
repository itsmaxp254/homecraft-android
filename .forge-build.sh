#!/usr/bin/env bash
# Local dev helper (not part of upstream): sync the Windows Forge checkout into WSL and build.
set -euo pipefail
. "$HOME/.cargo/env"
WIN_SRC=/mnt/c/Users/Maxp/capcraft-forge
WSL_SRC=$HOME/capcraft-forge
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export ANDROID_HOME="$HOME/android-sdk"
export ANDROID_NDK_HOME="$HOME/android-sdk/ndk/29.0.14206865"

if [ "${1:-}" != "--no-sync" ]; then
  echo "== syncing source =="
  mkdir -p "$WSL_SRC"
  rsync -a --delete \
    --exclude .git --exclude vendor --exclude target --exclude build --exclude .gradle \
    "$WIN_SRC/" "$WSL_SRC/"
fi

echo "== building =="
cd "$WSL_SRC/src"
eval "$(scripts/mobile-env.sh aarch64-linux-android)"
cd crates/homecraft-android/android
sh gradlew assembleDebug -Phomecraft.abis=arm64-v8a

mkdir -p /mnt/d/homecraft-build
cp app/build/outputs/apk/debug/app-debug.apk /mnt/d/homecraft-build/forge-debug.apk
ls -lh /mnt/d/homecraft-build/forge-debug.apk
