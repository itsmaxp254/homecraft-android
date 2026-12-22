# Speed-ramp and transition templates

Not built yet. The design, so the pieces that already exist are used rather than duplicated.

## What exists

- **AutoCut** places the picked clips on the main track and trims their lengths.
- **Speed curves**: a clip carries a speed curve with points over its length; the engine retimes
  audio and keyframes with it.
- **Transitions** are packages drawn at a cut by the compositor.
- **Presets** are folders under `concat-effects/packages`, embedded at build time.

## What a template is

A named recipe applied to the whole timeline after AutoCut:

1. **Beat** — cut points and ramp positions, as fractions of each clip's length, so a template fits
   clips of different durations.
2. **Speeds** — a curve per clip, e.g. `slow (0.5×) → snap (1.8×) → settle (1.0×)`.
3. **Transitions** — a package id and duration at each cut, e.g. `concat.whip-pan` 0.2 s.
4. **Look and sound** — an optional filter id and a sound effect at each ramp.

## First set

| Template | Shape | Feel |
|---|---|---|
| **Hard cut** | no ramps, cuts on the beat | fast, dry |
| **Snap zoom** | 1.0 → 2.0 → 1.0 over 3 frames, `concat.zoom-in` at the cut | punchy |
| **Slow-mo drop** | 0.4× for the first 40 %, then 1.0× | dramatic |
| **Whip through** | 1.0 → 1.6 out, `concat.whip-pan` 0.15 s, 1.6 → 1.0 in | continuous |
| **Beat sync** | one ramp per beat from the detected beats | musical |
| **Cinematic** | 0.6× entry, 1.0× hold, `concat.dissolve` 0.3 s | calm |

## How it is applied

One engine batch command per template: for each clip, a speed-curve update; for each cut, a
transition add. Nothing new in the renderer - the engine already does both per clip. The UI is a row
of template tiles shown after AutoCut, each previewed on the first two clips.

## Order of work

1. Templates as data (id, name, curve shapes, transition ids) - no engine change.
2. Apply function: one batch command, one undo step.
3. A row after AutoCut with the six tiles.
4. Measure export and playback cost with ramps on, since retiming is per-frame work.
