struct Params { amount: f32, tone: f32, split: f32, halation: f32, grain: f32, letterbox: f32 }

// Game footage as film. Everything that makes film read as film and a game as a game is inverted
// here: highlights roll instead of clipping, greens and blues are held back, the brights glow a
// little, the frame is grained, and the corners close.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    // the letterbox, before anything is sampled: a black band top and bottom on wide footage
    let aspect = frame.size.x / max(frame.size.y, 1.0);
    var bars = 0.0;
    if (params.letterbox > 0.5 && aspect > 1.0 && aspect < 2.39) {
        bars = (1.0 - aspect / 2.39) * 0.5 * (params.letterbox / 100.0);
    }
    if (uv.y < bars || uv.y > 1.0 - bars) {
        return vec4<f32>(0.0, 0.0, 0.0, 1.0);
    }

    let c = sample(uv);
    let tone = params.tone / 100.0;
    let split = params.split / 100.0;

    // the film curve first: a toe that settles the shadows and a shoulder that rolls the highlights
    var out = film_curve(c.rgb, 0.25 * tone + 0.10, 0.30 * tone + 0.12);
    // contrast in the middle, never into clipping
    out = s_curve(out, 0.30 * tone);
    // game greens and blues held back, skin and embers kept
    out = saturation(out, 0.90);
    out = hsl_band(out, 120.0, 60.0, 0.0, 1.0 - 0.12 * tone, 1.0);
    out = hsl_band(out, 215.0, 60.0, 0.0, 1.0 - 0.08 * tone, 1.0);
    out = hsl_band(out, 25.0, 40.0, 0.0, 1.06, 1.02);
    // teal shadows, amber highlights
    out = split_tone(out, vec3<f32>(-0.05, 0.02, 0.08), vec3<f32>(0.07, 0.03, -0.05), split);
    // halation: the brightest lights bloom, as they do through film
    if (params.halation > 0.5) {
        out = halation(uv, out, 0.72, 2.2, vec3<f32>(1.0, 0.55, 0.35), params.halation / 100.0 * 0.45);
    }
    // grain, fine, mostly in the middle tones
    if (params.grain > 0.5) {
        out += grain_at(uv, params.grain / 100.0 * 0.08);
    }
    out = vignette(out, uv, 0.35 * tone);
    return vec4<f32>(mix(c.rgb, clamp(out, vec3<f32>(0.0), vec3<f32>(1.0)), params.amount / 100.0), c.a);
}
