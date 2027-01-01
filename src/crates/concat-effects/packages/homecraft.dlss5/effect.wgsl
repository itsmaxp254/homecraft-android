struct Params { amount: f32, sharpen: f32, color: f32, denoise: f32 }

// One pass that does what an "enhancer" does on a phone: colour fringes cleaned before sharpening,
// edges crisped with contrast-adaptive sharpening held off skin, then a restrained grade - white
// balanced, vibrance and film curve - so the picture reads clearer and richer, not louder.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let t = texel();
    let l = sample(uv - vec2<f32>(t.x, 0.0)).rgb;
    let r = sample(uv + vec2<f32>(t.x, 0.0)).rgb;
    let u = sample(uv - vec2<f32>(0.0, t.y)).rgb;
    let d = sample(uv + vec2<f32>(0.0, t.y)).rgb;
    let across = (l + r + u + d) * 0.25;

    // 1) chroma clean-up: the neighbours' colour at this pixel's own brightness, so colour noise
    //    softens while the detail in the brightness stays for the sharpen below
    let here = luma(c.rgb);
    let there = max(luma(across), 1e-4);
    let chroma_soft = across * (here / there);
    let clean = params.denoise / 100.0 * 0.45;
    var base = mix(c.rgb, chroma_soft, clean);

    // 2) detail: contrast-adaptive, strongest on real edges, and skin takes less of it
    let mn = min(min(l, r), min(u, d));
    let mx = max(max(l, r), max(u, d));
    let range = clamp((mx - mn) * 4.0, vec3<f32>(0.0), vec3<f32>(1.0));
    let skin = skin_mask(base);
    let keep = 1.0 - skin * 0.5;
    let k = params.sharpen / 100.0 * (0.45 + range * 0.95) * keep;
    base = clamp(base + (base - across) * k, vec3<f32>(0.0), vec3<f32>(1.0));

    // 3) colour: balanced, richer where it is already colour, a soft film curve, split toned
    let col = params.color / 100.0;
    let skin2 = skin_mask(base);
    var out = white_balance(base, 6500.0);
    out = vibrance(out, 0.35 * col * (1.0 - skin2 * 0.5));
    out = saturation(out, 1.0 + 0.10 * col);
    out = film_curve(out, 0.08 * col, 0.10 * col);
    out = split_tone(out, vec3<f32>(-0.01, 0.0, 0.02), vec3<f32>(0.02, 0.015, -0.01), col);
    return vec4<f32>(mix(c.rgb, clamp(out, vec3<f32>(0.0), vec3<f32>(1.0)), params.amount / 100.0), c.a);
}
