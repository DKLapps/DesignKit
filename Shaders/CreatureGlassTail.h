//
//  CreatureGlassTail.h
//  DesignKit
//
//  What the bodies of glass share, second half: a pixel of the picture (the light on the ground,
//  the body, its glow), the swarm of particles over it and what it wears (CreatureWear.h).
//

    // A pixel of the picture, premultiplied; `at` runs from the bottom left.
    float4 pixel(float2 at) {
        float dark = u.options.x;
        float3 tone0 = u.tone0.xyz;
        float3 tone1 = u.tone1.xyz;
        float3 white = float3(1.0, 1.0, 1.0);
        float fov = u.view.w;
        float2 uv = (at - float2(u.view.x, u.view.y) * 0.5) * (2.0 / u.view.y);
        float3 ro = u.camera.xyz;
        float3 rd = normalize(u.cameraX.xyz * (uv.x * fov) + u.cameraY.xyz * (uv.y * fov) - u.cameraZ.xyz);
        float px = 2.0 * fov / u.view.y * length(ro) * 0.95;
        float4 col = float4(0.0, 0.0, 0.0, 0.0);

        // The floor: a soft shadow, its colour, and the light the glass throws into it.
        if (rd.y < -0.001) {
            float3 g = ro + rd * (-ro.y / rd.y);
            float2 o = float2(g.x - u.base.x, g.z - u.base.z);
            float up = max(u.base.y, 0.0);
            float k = 1.0 / (1.0 + up * 1.6);
            float r2 = dot(o, o) / (1.0 + max(-u.shape.x, 0.0));
#if BODY == 2
            // The slime's foot is wider than a sphere's: its light and shadow come out from under it.
            r2 = r2 / 1.9;
            float fade = ease(2.30, 1.0, length(o));
            float pool = 1.5;
#else
            float fade = ease(1.75, 0.7, length(o));
            float pool = 5.0;
#endif
            float sh = (exp(-r2 * 2.1 * k) * 0.26 + exp(-r2 * 6.0) * 0.16 * exp(-up * 6.0)) * k * fade;
#if BODY == 2
            sh += 0.24 * exp(-max(length(o) * sqrt(1.0 + u.shape.x) - 1.06, 0.0) * 13.0) * k;
#endif
            col = float4(tone0 * (0.30 * (1.0 - dark) * sh), sh);
            float li = exp(-r2 * 1.9) * mix(0.16, 0.34, dark) * k * fade;
            col = over(col, mix(tone0, tone1, 0.35), li);
            float2 oc = o - float2(0.10, 0.10);
            float ca = exp(-dot(oc, oc) * pool) * mix(0.55, 0.42, dark) * k * fade;
            col = over(col, mix(tone1, white, mix(0.35, 0.05, dark)), ca);
        }

        float4 coin = coinHit(ro, rd, 0.27);
        float3 oc = ro - middle();
        float bq = dot(oc, rd);
        float dq = bq * bq - dot(oc, oc) + REACH * REACH;
        float hit = 1000.0;
        float near = 10.0;
        float nearAt = 0.0;
        if (dq > 0.0) {
            float s = sqrt(dq);
            float t = max(-bq - s, 0.0);
            float end = -bq + s;
            for (int i = 0; i < STEPS; i++) {
                float d = distanceTo(ro + rd * t);
                if (d < near) {
                    near = d;
                    nearAt = t;
                }
                if (d < 0.0012) {
                    hit = t;
                    break;
                }
                t += d * 0.86;
                if (t > end) { break; }
            }
            if (hit > 999.0 && near < px * 1.2) { hit = nearAt; }
        }

        // The rim's light, spilling out.
#if BODY == 3
        if (near < 1.0) {
            near = hit < 999.0 ? 0.0 : max(near, 0.0);
#else
        if (near > 0.0012 && near < 1.0) {
#endif
            float3 pn = ro + rd * nearAt - middle();
            float cr = crest(float2(dot(pn, u.cameraX.xyz), dot(pn, u.cameraY.xyz)));
            float3 rim = mix(tone1, white, 0.35 + 0.35 * cr);
            float g1 = (exp(-near * 34.0) * 0.55 + exp(-near * 11.0) * 0.55) * cr * mix(0.42, 0.90, dark);
            float g2 = exp(-near * 4.2) * mix(0.13, 0.17, dark);
#if BODY == 0
            g2 *= mix(1.6, 1.4, dark);
#elif BODY == 1
            g1 *= 0.35;
            g2 *= mix(1.1, 1.0, dark);
#elif BODY == 2
            g1 *= 0.25;
            g2 *= mix(1.0, 1.9, dark);
#else
            // A flame lights the air round it.
            near = near / 0.80;
            g1 = exp(-near * 9.0) * mix(0.34, 0.60, dark);
            g2 = exp(-near * 2.6) * mix(0.26, 0.42, dark) * (0.7 + 0.3 * u.options.w);
            rim = mix(tone0, tone1, 0.35);
#endif
            float a = min(g1 + g2, 0.9) * ease(0.62, 0.30, near);
#if BODY == 2
            a *= ease(1.62, 1.12, length(pn));
#elif BODY != 0
            a *= ease(1.85, 1.35, length(pn));
#endif
            col = over(col, mix(tone0, rim, g1 / max(g1 + g2, 0.0001)), a);
        }

        if (hit < 999.0) {
            float3 p = ro + rd * hit;
            float3 n = normalAt(p);
            float4 b = shade(p, n, rd);
            // Increase Contrast: a wide edge, deep on a light page and bright on a dark one.
            float band = u.cameraX.w * ease(0.58, 0.80, 1.0 - unit(-dot(n, rd)));
            b = float4(mix(b.xyz, mix(tone0 * 0.38, mix(tone1, white, 0.55), dark), band * 0.92), max(b.w, band * 0.96));
            if (near > 0.0012) { b.w *= ease(px * 1.2, 0.0, near); }
            col = over(col, min(b.xyz, white), b.w);
        }

#if BODY == 3
        // A tall flame goes out before the picture ends.
        float inside = ease(1.0, 0.84, uv.y);
        col = float4(col.xyz * inside, col.w * inside);
#endif
        if (coin.x < hit) { col = float4(coinShade(coin.yzw, rd), 1.0); }
        return col;
    }
};

#include "CreatureWear.h"

struct GlassCorner {
    float4 position [[position]];
};

struct GlassParticle {
    float4 place;       // xyz: in the world; w: radius
    float4 colour;      // rgb; w: opacity
    float4 stretch;     // xy: which way it is drawn out, and by how much
};

struct GlassSpark {
    float4 position [[position]];
    float size [[point_size]];
    float4 colour;
    float4 stretch;     // xy: the direction; z: the amount; w: dark
};

}  // namespace

using namespace BODY_SPACE;

// One triangle over the whole picture.
vertex GlassCorner BODY_NAME(Vertex)(uint id [[vertex_id]]) {
    GlassCorner out;
    out.position = float4(id == 1 ? 3.0 : -1.0, id == 2 ? 3.0 : -1.0, 0.0, 1.0);
    return out;
}

fragment float4 BODY_NAME(Fragment)(GlassCorner in [[stage_in]],
                             constant GlassUniforms &u [[buffer(0)]]) {
    GlassBody body{u, 1.0};
    return body.pixel(float2(in.position.x, u.view.y - in.position.y));
}

// What it wears, over the body and its swarm.
fragment float4 BODY_NAME(WearFragment)(GlassCorner in [[stage_in]],
                                 constant GlassUniforms &u [[buffer(0)]],
                                 constant WearUniforms &w [[buffer(1)]]) {
    GlassBody body{u, 1.0};
    GlassWear wear{u, w, body};
    return wear.pixel(float2(in.position.x, u.view.y - in.position.y));
}

vertex GlassSpark BODY_NAME(SwarmVertex)(uint id [[vertex_id]],
                             device const GlassParticle *particles [[buffer(0)]],
                             constant GlassUniforms &u [[buffer(1)]]) {
    GlassParticle p = particles[id];
    float3 d = p.place.xyz - u.camera.xyz;
    float z = -dot(d, u.cameraZ.xyz);
    float fov = u.view.w;
    float k = length(p.stretch.xy);
    GlassSpark out;
    out.position = float4(dot(d, u.cameraX.xyz) / (z * fov) * u.view.y / u.view.x,
                          dot(d, u.cameraY.xyz) / (z * fov), 0.0, 1.0);
    out.size = 4.4 * (1.0 + k) * p.place.w / (z * fov) * u.view.y * 0.5;
    float dark = u.options.x;
    float3 white = float3(1.0, 1.0, 1.0);
    // What flies off fades before the picture ends.
    float inside = 1.0 - smoothstep(0.68, 0.96, out.position.y);
    out.colour = float4(mix(p.colour.xyz * 0.55 + white * 0.45, p.colour.xyz * 0.8 + white * 0.2, dark),
                        p.colour.w * inside);
    float2 way = float2(1.0, 0.0);
    if (k > 0.001) { way = p.stretch.xy / k; }
    out.stretch = float4(way.x, way.y, k, dark);
    return out;
}

// A soft disc, drawn out along its way through the glass.
fragment float4 BODY_NAME(SwarmFragment)(GlassSpark in [[stage_in]], float2 at [[point_coord]]) {
    float2 q = float2((at.x - 0.5) * 4.4, (0.5 - at.y) * 4.4);
    float2 way = in.stretch.xy;
    float l = length(float2(dot(q, way), (q.x * way.y - q.y * way.x) * (1.0 + in.stretch.z)));
    float a = 1.0 - smoothstep(0.7, 1.0, l)
        + 0.22 * exp(-l * l * 1.1) * mix(0.4, 1.0, in.stretch.w) * (1.0 - smoothstep(1.6, 2.2, l));
    a = min(1.0, a * in.colour.w);
    return float4(in.colour.xyz * a, a);
}
