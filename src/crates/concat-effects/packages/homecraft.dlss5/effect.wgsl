struct Params { amount: f32, sharpen: f32, color: f32, denoise: f32 }

// Enhancement with teeth: the picture is cleaned, given local contrast (clarity, from a wide soft
// pass so the push is on structure rather than pixels), sharpened on its edges, and graded - colour
// and light together - the way an "enhance" button is felt rather than measured.
// Clarity bites harder in the middle of the range, where texture lives, and barely in the ends.
fn luma_weight(rgb: vec3<f32>) -> f32 {
    let y = clamp(luma(rgb), 0.0, 1.0);
    return 0.35 + 1.15 * y * (1.0 - y);
}
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let t = texel();
    let l = sample(uv - vec2<f32>(t.x, 0.0)).rgb;
    let r = sample(uv + vec2<f32>(t.x, 0.0)).rgb;
    let u = sample(uv - vec2<f32>(0.0, t.y)).rgb;
    let d = sample(uv + vec2<f32>(0.0, t.y)).rgb;
    let across = (l + r + u + d) * 0.25;

    // 1) chroma clean-up before anything is pushed
    let here = luma(c.rgb);
    let there = max(luma(across), 1e-4);
    let chroma_soft = across * (here / there);
    let clean = params.denoise / 100.0 * 0.4;
    var base = mix(c.rgb, chroma_soft, clean);

    // 2) clarity: a wide soft pass, and the difference pushed back in - structure, not pixels
    let wide = soften(uv, 12.0);
    let clarity = params.sharpen / 100.0 * 0.85;
    base = clamp(base + (base - wide) * clarity * luma_weight(base), vec3<f32>(0.0), vec3<f32>(1.0));

    // 3) edge sharpening, contrast-adaptive and held off skin
    let mn = min(min(l, r), min(u, d));
    let mx = max(max(l, r), max(u, d));
    let range = clamp((mx - mn) * 3.0, vec3<f32>(0.0), vec3<f32>(1.0));
    let skin = skin_mask(base);
    let keep = 1.0 - skin * 0.45;
    let k = params.sharpen / 100.0 * (0.35 + range * 0.8) * keep;
    base = clamp(base + (base - across) * k, vec3<f32>(0.0), vec3<f32>(1.0));

    // 4) grade: a small lift and S-curve for presence, richer colour, film toe, warm windows
    let col = params.color / 100.0;
    let skin2 = skin_mask(base);
    var out = white_balance(base, 6500.0);
    out = out * (1.0 + 0.06 * col);
    out = s_curve(out, 0.18 * col);
    out = vibrance(out, 0.45 * col * (1.0 - skin2 * 0.5));
    out = saturation(out, 1.0 + 0.14 * col);
    out = film_curve(out, 0.06 * col, 0.10 * col);
    out = split_tone(out, vec3<f32>(-0.01, 0.0, 0.02), vec3<f32>(0.02, 0.015, -0.01), col);
    return vec4<f32>(mix(c.rgb, clamp(out, vec3<f32>(0.0), vec3<f32>(1.0)), params.amount / 100.0), c.a);
}


