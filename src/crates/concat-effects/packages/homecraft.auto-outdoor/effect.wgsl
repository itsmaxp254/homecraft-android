struct Params { amount: f32 }

// Balanced first, then separated: white is neutral, the curve is a soft film one, and each hue
// takes its own small lift - greens and foliage more than skin - so no colour drags another.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    // Landscape's recipe - it is nearly the look wanted - balanced first, and with the skin it
    // lacked: white neutral, faces lifted and warmed, foliage and sky still their own bands.
    var out = white_balance(c.rgb, 6300.0);
    out = vibrance(out, 0.55);
    out = saturation(out, 1.20);
    out = contrast(out, 1.16);
    out = film_curve(out, 0.10, 0.12);
    out = hsl_band(out, 120.0, 70.0, 0.0, 1.35, 1.0);
    out = hsl_band(out, 215.0, 60.0, 0.0, 1.22, 1.0);
    // the skin Landscape leaves alone: richer, a touch lighter and warmer, never orange
    out = hsl_band(out, 25.0, 40.0, 0.0, 1.12, 1.05);
    out = tint_midtones(out, vec3<f32>(0.02, 0.01, -0.01), 0.5);
    out = split_tone(out, vec3<f32>(-0.03, 0.02, 0.05), vec3<f32>(0.05, 0.03, -0.02), 0.8);
    out = vignette(out, uv, 0.08);
    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
