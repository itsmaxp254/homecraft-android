struct Params { amount: f32, tone: f32, split: f32, halation: f32, grain: f32, letterbox: f32 }

// Game footage as film. Highlights roll instead of clipping, the shadows go teal while the lights
// stay golden, game greens and blues are held back, the brightest lights bloom, and the frame is
// grained. Tuned on a 120fps desert firefight at midday.
fn effect(uv: vec2<f32>) -> vec4<f32> {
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

    // the film curve: a toe that settles the shadows, a shoulder that rolls the highlights
    var out = film_curve(c.rgb, 0.18 + 0.22 * tone, 0.14 + 0.12 * tone);
    // contrast through the middle, never into clipping
    out = s_curve(out, 0.24 + 0.20 * tone);
    // a touch of light left in the blacks, as a print has
    out = matte(out, 0.012 * tone, 0.995);
    // the game's own palette held back: its greens and blues are the giveaway, embers kept
    out = saturation(out, 0.86 - 0.08 * tone);
    out = hsl_band(out, 120.0, 70.0, 0.0, 1.0 - 0.20 * tone, 1.0);
    out = hsl_band(out, 200.0, 60.0, 0.0, 1.0 - 0.14 * tone, 1.0);
    out = hsl_band(out, 25.0, 40.0, 0.0, 1.0 + 0.08 * tone, 1.02);
    // teal shadows, golden windows
    out = split_tone(out, vec3<f32>(-0.05, 0.01, 0.09), vec3<f32>(0.08, 0.04, -0.05), split);
    // halation: the brights bloom, as they do through film
    if (params.halation > 0.5) {
        out = halation(uv, out, 0.75, 2.0, vec3<f32>(1.0, 0.6, 0.35), params.halation / 100.0 * 0.5);
    }
    if (params.grain > 0.5) {
        out += grain_at(uv, params.grain / 100.0 * 0.07);
    }
    out = vignette(out, uv, 0.50 * tone);
    return vec4<f32>(mix(c.rgb, clamp(out, vec3<f32>(0.0), vec3<f32>(1.0)), params.amount / 100.0), c.a);
}
