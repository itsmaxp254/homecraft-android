struct Params { hue: f32, width: f32, radiance: f32, evenness: f32, amount: f32 }

// Skin alone. The mask is the picture's own skin likelihood times a band around the hue the face
// actually is - so darker and lighter skin both work, and nothing off the face is touched.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let on_skin = skin_mask(c.rgb) * hue_mask(c.rgb, params.hue, params.width);
    // radiance lifts the face; evenness pulls the colour toward the band's own, which is what
    // settling a blotchy cheek looks like close up.
    let radiance = params.radiance / 100.0;
    let evenness = params.evenness / 100.0;
    var out = hsl_band(c.rgb, params.hue, params.width, 0.0, 1.0 - evenness * 0.25, 1.0 + radiance * 0.12);
    out = mix(c.rgb, out, clamp(on_skin, 0.0, 1.0) * params.amount / 100.0);
    return vec4<f32>(out, c.a);
}
