struct Params { amount: f32, temperature: f32 }

// Balanced first, then separated: white is neutral, the curve is a soft film one, and each hue
// takes its own small lift - greens and foliage more than skin - so no colour drags another.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    // Adaptive: the grade measures the pixel it is on. Vivid colour and skin get less of it, a
    // flat picture gets all of it - so a loud photo is not made louder, and a face is not warmed.
    let chroma = chroma_of(c.rgb);
    let vivid = smoothstep(0.18, 0.55, chroma);      // 0 on muted colour, 1 on already-rich
    let skin = skin_mask(c.rgb);
    let weight = 1.0 - vivid * 0.7 - skin * 0.55;     // how much this pixel takes
    var out = white_balance(c.rgb, params.temperature);
    out = out * 0.96;
    out = vibrance(out, 0.50);
    out = saturation(out, 1.0 + 0.18 * clamp(weight, 0.0, 1.0));
    out = contrast(out, 1.14);
    out = film_curve(out, 0.10, 0.12);
    out = hsl_band(out, 120.0, 70.0, 0.0, 1.0 + 0.32 * clamp(weight, 0.0, 1.0), 1.0);
    out = hsl_band(out, 215.0, 60.0, 0.0, 1.0 + 0.20 * clamp(weight, 0.0, 1.0), 1.0);
    // no cool floor now: the split keeps the shadows neutral and warms only a little on top
    out = split_tone(out, vec3<f32>(-0.005, 0.0, 0.0), vec3<f32>(0.025, 0.015, -0.005), 0.5);
    out = vignette(out, uv, 0.08);
    // the picture as it is, at the strength the editor measured for this clip
    out = mix(c.rgb, out, clamp(weight, 0.0, 1.0));
    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
