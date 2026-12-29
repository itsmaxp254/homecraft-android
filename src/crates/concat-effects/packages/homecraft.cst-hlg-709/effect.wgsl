struct Params { amount: f32 }

// HLG -> linear light (ITU-R BT.2100), the wide gamut narrowed to Rec.709 with its own 3x3, then
// Rec.709's OETF. Constants are the standard's, not tuned by eye.
fn hlg_linear(v: f32) -> f32 {
    let a = 0.17883277;
    let b = 0.28466892;
    let c = 0.55991073;
    return select(v * v / 3.0, (exp((v - c) / a) + b) / 12.0, v > 1.0 / 12.0);
}

fn to_709(v: f32) -> f32 {
    let x = max(v, 0.0);
    return select(4.5 * x, 1.099 * pow(x, 0.45) - 0.099, x >= 0.018);
}

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    // decode each channel through HLG
    let r = hlg_linear(c.r);
    let g = hlg_linear(c.g);
    let b = hlg_linear(c.b);
    // Rec.2020 -> Rec.709 (BT.2087 tables)
    let r709 = 1.6605 * r - 0.5876 * g - 0.0728 * b;
    let g709 = -0.1246 * r + 1.1329 * g - 0.0083 * b;
    let b709 = -0.0182 * r - 0.1006 * g + 1.1187 * b;
    let wide = vec3<f32>(r709, g709, b709);
    // gamut compression before the encode: out-of-range colour comes in without clipping hard
    let luma = dot(wide, vec3<f32>(0.2126, 0.7152, 0.0722));
    let compressed = mix(vec3<f32>(luma), wide, 0.85);
    let encoded = vec3<f32>(
        to_709(compressed.r),
        to_709(compressed.g),
        to_709(compressed.b),
    );
    return vec4<f32>(mix(c.rgb, clamp(encoded, vec3<f32>(0.0), vec3<f32>(1.0)), params.amount / 100.0), c.a);
}
