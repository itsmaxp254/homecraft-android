struct Params { amount: f32, greens: f32, blues: f32, warmth: f32 }

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    // Auto daylight's recipe: the picture's own strength first, then a soft film curve and a
    // small per-scene offset. Every look in the family is this, moved only in temperature,
    // exposure, the two tints and the vignette.
    let chroma = chroma_of(c.rgb);
    let vivid = smoothstep(0.18, 0.55, chroma);
    let skin = skin_mask(c.rgb);
    let weight = clamp(1.0 - vivid * 0.7 - skin * 0.55, 0.0, 1.0);
    var out = white_balance(c.rgb, 6500.0);
    out = out * 0.94;
    out = vibrance(out, 0.50);
    out = saturation(out, 1.0 + 0.18 * weight);
    out = contrast(out, 1.14);
    out = film_curve(out, 0.10, 0.12);
    out = hsl_band(out, 120.0, 70.0, 0.0, 1.0 + 0.32 * weight, 1.0);
    out = hsl_band(out, 215.0, 60.0, 0.0, 1.0 + 0.24 * weight, 1.0);
    out = split_tone(out, vec3<f32>(-0.03, 0.02, 0.06), vec3<f32>(0.03, 0.02, -0.02), 0.6);
    out = vignette(out, uv, 0.1);
    out = mix(c.rgb, out, weight);
    out = hsl_band(out, 120.0, 60.0, 0.0, 1.0 + params.greens / 100.0 * 0.45, 1.0);
    out = hsl_band(out, 215.0, 55.0, 0.0, 1.0 + params.blues / 100.0 * 0.40, 1.0);
    out = tint_midtones(out, vec3<f32>(0.05, 0.02, -0.03), params.warmth / 100.0 * 0.8);
    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
