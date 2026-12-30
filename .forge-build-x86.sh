#!/usr/bin/env bash
# Local dev helper: the x86_64 APK the emulator runs.
set -euo pipefail
. "$HOME/.cargo/env"
WIN_SRC=/mnt/c/Users/Maxp/capcraft-forge
WSL_SRC=$HOME/capcraft-forge
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export ANDROID_HOME="$HOME/android-sdk"
export ANDROID_NDK_HOME="$HOME/android-sdk/ndk/29.0.14206865"

rsync -a --delete \
  --exclude .git --exclude vendor --exclude target --exclude build --exclude .gradle \
  "$WIN_SRC/" "$WSL_SRC/"

cd "$WSL_SRC/src"
eval "$(scripts/mobile-env.sh x86_64-linux-android)"
cd crates/homecraft-android/android
sh gradlew assembleDebug -Phomecraft.abis=x86_64

mkdir -p /mnt/d/homecraft-build
cp app/build/outputs/apk/debug/app-debug.apk /mnt/d/homecraft-build/homecraft-x86_64.apk
ls -lh /mnt/d/homecraft-build/homecraft-x86_64.apk
