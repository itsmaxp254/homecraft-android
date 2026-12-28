struct Params { amount: f32, temperature: f32 }

// Cinematic, not louder: a filmic curve that rolls highlights and lifts blacks, colour held
// back, teal in the shadows, warmth only on top, and skin taking less of all of it.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let skin = skin_mask(c.rgb);
    let weight = 1.0 - skin * 0.45;
    var out = white_balance(c.rgb, params.temperature);
    out = out * 0.94;
    out = film_curve(out, 0.30, 0.35);
    out = s_curve(out, 0.28);
    out = contrast(out, 1.10);
    out = matte(out, 0.035, 0.985);
    out = saturation(out, 0.92);
    out = vibrance(out, 0.15);
    out = split_tone(out, vec3<f32>(-0.05, 0.01, 0.07), vec3<f32>(0.06, 0.02, -0.04), 0.8);
    // skin: a touch richer and warmer, never teal
    out = hsl_band(out, 25.0, 35.0, 0.0, 1.04, 1.01);
    out = vignette(out, uv, 0.35);
    out = mix(c.rgb, out, clamp(weight, 0.0, 1.0));
    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
