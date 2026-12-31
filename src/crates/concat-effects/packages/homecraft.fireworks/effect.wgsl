struct Params { amount: f32, speed: f32, size: f32 }

// Fireworks, as they read on a phone: a burst every two and a half seconds somewhere in the sky,
// forty-eight sparks thrown out from one centre, each with a short trail, falling as they fade.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let aspect = frame.size.x / max(frame.size.y, 1.0);
    let cols = max(round(3.0 * aspect), 1.0);
    let cell = floor(vec2<f32>(uv.x * cols, uv.y * 3.0));
    if (hash(cell, 3.0) >= params.amount / 100.0 * 0.85) {
        return c;
    }
    let period = 2.5;
    let t0 = hash(cell, 5.0) * period;
    let t = fract((frame.time - t0) / period) * period;
    let life = 1.6;
    if (t > life) {
        return c;
    }
    let age = t / life;
    // the burst sits in the upper half of its cell, where sky is
    let centre = vec2<f32>((cell.x + 0.5) / cols, 0.28 + (cell.y + 0.5) / 3.0 * 0.45);
    let px = vec2<f32>(1.0 / cols, 1.0 / 3.0);
    let speed = 0.5 + params.speed / 100.0 * 0.9;
    let size = 0.5 + params.size / 100.0 * 1.1;
    var rgb = c.rgb;
    var lit = 0.0;
    for (var i = 0; i < 48; i++) {
        let h = hash(cell, f32(i) + 17.0);
        let ang = h * 6.28318;
        let sp = (0.40 + 0.60 * hash(cell, f32(i) + 41.0)) * speed;
        var spark = 0.0;
        // three samples back along the path make the trail
        for (var k = 0; k < 3; k++) {
            let back = f32(k) * 0.07;
            let tt = max(t - back, 0.0);
            let reach = tt * sp * 0.55;
            let fall = 0.5 * tt * tt * 0.35;
            let pos = centre + vec2<f32>(cos(ang) * reach * 0.9, sin(ang) * reach * 0.9 + fall);
            let d = (uv - pos) / px;
            let r = (0.11 * size * (1.0 - 0.6 * age) + 0.015) * (1.0 - f32(k) * 0.28);
            spark = max(spark, 1.0 - smoothstep(r, r + 0.05, length(d)));
        }
        let fade = (1.0 - age) * (1.0 - age);
        let tint = mix(
            vec3<f32>(1.0, 0.55, 0.15),
            vec3<f32>(1.0, 0.95, 0.60),
            hash(cell, f32(i) + 53.0),
        );
        rgb += tint * spark * fade * 1.5;
        lit = max(lit, spark * fade);
    }
    return vec4<f32>(min(rgb, vec3<f32>(1.6)), max(c.a, clamp(lit, 0.0, 1.0)));
}
