#!/usr/bin/env bash
# Local dev helper: the x86_64 phone libraries the emulator's engine needs.
set -euo pipefail
. "$HOME/.cargo/env"
export ANDROID_HOME="$HOME/android-sdk"
export ANDROID_NDK_HOME="$HOME/android-sdk/ndk/29.0.14206865"
cd "$HOME/capcraft-forge/src"
scripts/ffmpeg-mobile.sh x86_64-linux-android
scripts/sherpa-mobile.sh x86_64-linux-android
echo "x86_64 libraries ready"
