# HomeCraft

<p align="center">
  <img src="docs/images/forge-512.png" alt="HomeCraft's icon: a glossy house whose door is a play button, on a gradient tile" width="128">
</p>

<p align="center">
  <a href="https://github.com/itsmaxp254/homecraft-android/releases/latest"><img src="https://img.shields.io/github/v/release/itsmaxp254/homecraft-android?label=download&color=2ea44f" alt="Download the latest release"></a>
  <img alt="Android 10 (API 29) and up" src="https://img.shields.io/badge/Android-10%2B-blue?style=flat">
  <img alt="About 55 MB" src="https://img.shields.io/badge/download-~55%20MB-blue?style=flat">
  <img alt="AGPL-3.0-or-later" src="https://img.shields.io/badge/license-AGPL--3.0--or--later-blue?style=flat">
</p>

**HomeCraft** is a free video editor for Android that keeps your work on your phone. Trim, split and
speed clips; add text, stickers and overlays; apply filters, effects and transitions; caption what is
said; and export at up to 4K — all on the device, with no account and no cloud.

## Download

**[Get the latest APK from Releases](https://github.com/itsmaxp254/homecraft-android/releases/latest)** — about **55 MB**.
Android 10 or newer. Install it directly, or with [Obtainium](https://github.com/ImranR98/Obtainium)
to be notified of each new build.

## What it does

- **Editing** — trim, split, delete, duplicate, multi-select, undo and redo, pinch to zoom; speed and
  curves, freeze frame, reverse, crop, mask, chroma key, keyframes.
- **Layers** — overlays with blend modes, opacity, transform and animations.
- **Colour** — the 15 HomeCraft presets, Adjust (exposure, temperature/tint, highlights, shadows,
  whites, blacks, clarity, grain, HSL bands, curves, colour wheels), and `.cube` LUT import. A look is
  applied to the clip, not to the timeline.
- **Effects and transitions** — video effects, body effects and transitions, previewed on your own
  footage.
- **Text and stickers** — templates, fonts, styles, word art, bubbles, animations, text to speech.
- **Captions** — typed, generated on the phone from what is said, or imported from subtitles.
- **Sound** — sound effects, voiceover, extract audio, voice effects, noise reduction.
- **Photo editing** — photographs open in their own screen with the presets and Adjust, not on a timeline.
- **Export** — 480p to 4K, 24 to 60 fps, GIF and photo, with presets for **TikTok, YouTube and WhatsApp**,
  saved to the gallery or shared.

## Building

*One Gradle command builds the app: it compiles the Rust engine with [cargo-ndk](https://github.com/bbqsrc/cargo-ndk) and generates the Kotlin bindings.*

```sh
cd src
scripts/ffmpeg-mobile.sh aarch64-linux-android
scripts/sherpa-mobile.sh aarch64-linux-android
eval "$(scripts/mobile-env.sh aarch64-linux-android)"
cd crates/homecraft-android/android
./gradlew assembleRelease -P homecraft.abis=arm64-v8a
```

Requires Rust (the toolchain in `src/rust-toolchain.toml`), JDK 17+, Android SDK with NDK
`29.0.14206865`, cmake, clang and libclang. The release pipeline in `.github/workflows` does the same.

## Credits and licence

HomeCraft is built on **[Concat](https://github.com/jub0t/Concat)** by Jareer Abdullah and the Concat
contributors, and on the original **[CapCraft for Android](https://github.com/artcraft-android/capcraft-android)**
work. All credit for that work is theirs; this build is maintained separately from it.

Licensed under the **[GNU Affero General Public License, version 3 or later](LICENSE)**. See
[CREDITS.md](CREDITS.md) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

HomeCraft is not affiliated with, endorsed by or connected to ByteDance or CapCut.
