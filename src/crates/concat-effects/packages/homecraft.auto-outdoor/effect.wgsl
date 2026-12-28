struct Params { amount: f32 }

// Balanced first, then separated: white is neutral, the curve is a soft film one, and each hue
// takes its own small lift - greens and foliage more than skin - so no colour drags another.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    // Landscape's recipe, balanced in neutral white and taken down a touch; faces are graded
    // through the skin mask alone, so only skin is lifted and nothing else drifts warm.
    var out = white_balance(c.rgb, 6400.0);
    out = out * 0.95;
    out = vibrance(out, 0.50);
    out = saturation(out, 1.18);
    out = contrast(out, 1.14);
    out = film_curve(out, 0.10, 0.12);
    out = hsl_band(out, 120.0, 70.0, 0.0, 1.32, 1.0);
    out = hsl_band(out, 215.0, 60.0, 0.0, 1.20, 1.0);
    out = split_tone(out, vec3<f32>(-0.03, 0.02, 0.05), vec3<f32>(0.03, 0.02, -0.01), 0.6);
    out = vignette(out, uv, 0.08);
    // faces: less of the grade, a little saturation only - the warmth stays out of them
    let skin = skin_mask(c.rgb);
    let for_skin = saturation(c.rgb, 1.04);
    out = mix(out, for_skin, skin * 0.65);
    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
