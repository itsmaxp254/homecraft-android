struct Params { amount: f32, speed: f32, size: f32 }

// Fireworks. The frame is cut into cells, each one a burst on a three-second cycle from its own
// moment; a burst throws twenty-four sparks outward that fall as they fade, in golds and ambers.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let aspect = frame.size.x / max(frame.size.y, 1.0);
    let cols = max(round(10.0 * aspect), 1.0);
    let cell = floor(vec2<f32>(uv.x * cols, uv.y * 10.0));
    if (hash(cell, 3.0) >= params.amount / 100.0 * 0.55) {
        return c;
    }
    // each cell bursts once every three seconds
    let period = 3.0;
    let t0 = hash(cell, 5.0) * period;
    let t = fract((frame.time - t0) / period) * period;
    let life = 1.4;
    if (t > life) {
        return c;
    }
    let age = t / life;
    let centre = vec2<f32>((cell.x + 0.5) / cols, (cell.y + 0.5) / 10.0);
    let px = vec2<f32>(1.0 / cols, 1.0 / 10.0);
    let speed = 0.6 + params.speed / 100.0 * 0.9;
    let size = 0.6 + params.size / 100.0 * 1.2;
    var rgb = c.rgb;
    var lit = 0.0;
    for (var i = 0; i < 24; i++) {
        let h = hash(cell, f32(i) + 31.0);
        let ang = h * 6.28318;
        let sp = (0.35 + 0.65 * hash(cell, f32(i) + 41.0)) * speed;
        let reach = t * sp * 0.32;
        let fall = 0.22 * t * t;
        let pos = centre + vec2<f32>(
            cos(ang) * reach * px.x,
            sin(ang) * reach * px.y + fall * px.y,
        );
        let d = (uv - pos) / px;
        let r = 0.12 * size * (1.0 - 0.65 * age) + 0.02;
        let dot_shape = 1.0 - smoothstep(r, r + 0.08, length(d));
        let fade = (1.0 - age) * (1.0 - age);
        let tint = mix(
            vec3<f32>(1.0, 0.52, 0.12),
            vec3<f32>(1.0, 0.92, 0.55),
            hash(cell, f32(i) + 53.0),
        );
        rgb += tint * dot_shape * fade;
        lit = max(lit, dot_shape * fade);
    }
    let glow = clamp(lit, 0.0, 1.0);
    return vec4<f32>(rgb, max(c.a, glow));
}
