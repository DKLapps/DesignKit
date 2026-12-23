//
//  CreatureGlassHead.h
//  DesignKit
//
//  What the bodies of glass of `ParticleCreature` share (CreatureGlassRenderer.swift), first half:
//  the numbers a frame comes with, the soft wall, the coin, the highlights. A body's own file
//  (CreatureDrop.metal, CreatureAquarium.metal, CreatureSlime.metal, CreatureSpark.metal) defines
//  BODY, BODY_SPACE and BODY_NAME, includes this, adds its `distanceTo` and `shade`, and ends with
//  CreatureGlassTail.h.
//

    #include <metal_stdlib>
    using namespace metal;

    struct GlassUniforms {
        float4 view;        // resolution x, y; time; tangent of half the field of view
        float4 camera;
        float4 cameraX;
        float4 cameraY;
        float4 cameraZ;
        float4 tone0;
        float4 tone1;
        float4 tone2;
        float4 tone3;
        float4 base;        // xyz: where the body stands; w: yaw
        float4 shape;       // squash, twist, lean x, lean z
        float4 wobble;      // xyz: the soft modes; w: how lively the wall is
        float4 dent;        // xyz: direction; w: depth
        float4 ripple;      // xyz: where it starts; w: phase
        float4 coin;        // xyz: centre; w: size
        float4 coinNormal;
        float4 touch;       // xyz: direction; w: strength
        float4 gold;        // the coin's wave: radius, strength; z: ripple's height; w: highlight
        float4 options;     // x: dark; y: rays of light (3: a rainbow edge, 1: none); z: the
                            // flame's height; w: the light in the middle
        float4 lights[7];   // xyz: a soft light or a bubble inside; w: radius. The bowl: TankShader
    };

    constant float CENTER = 1.06;

    struct GlassLook {
        float ndv;
        float e;            // 0 facing the viewer, 1 at the edge
        float2 sn;          // the normal on the screen
        float cr;
        float3 q;           // the point in the body's own space
        float3 dir;
        float chord;        // how far the ray goes on to the body's middle
        float b2;           // how near it passes it, squared
        float touch;
    };

    struct GlassBody {
        constant GlassUniforms &u;
        float alpha;

        float ease(float a, float b, float x) {
            float t = clamp((x - a) / (b - a), 0.0, 1.0);
            return t * t * (3.0 - 2.0 * t);
        }
        float unit(float x) { return clamp(x, 0.0, 1.0); }
        float3 sun() { return normalize(float3(-0.46, 0.76, 0.46)); }

        // World to the body's own space: the lean, the squash and the twist undone.
        float3 toBody(float3 p) {
            float3 q = p - u.base.xyz;
            float y = max(q.y, 0.0);
            q = float3(q.x - u.shape.z * y * y * 0.32, q.y, q.z - u.shape.w * y * y * 0.32);
            float sy = 1.0 + u.shape.x;
            float sx = rsqrt(sy);
            q = float3(q.x / sx, q.y / sy, q.z / sx);
            float a = u.base.w + u.shape.y * (q.y - 0.3);
            float c = cos(a);
            float s = sin(a);
            return float3(c * q.x - s * q.z, q.y - CENTER, s * q.x + c * q.z);
        }

        // How far the soft wall stands off the sphere: its modes, a finger's dent, slow waves,
        // a tap's ripple.
        float softness(float3 n) {
            float d = u.wobble.x * (n.x * n.x - n.y * n.y) + u.wobble.y * 2.0 * n.x * n.y
                + u.wobble.z * (3.0 * n.z * n.z - 1.0) * 0.5;
            float3 a = n - u.dent.xyz;
            float l2 = dot(a, a);
            d += u.dent.w * (0.34 * exp(-l2 * 1.1) - 1.34 * exp(-l2 * 4.2));
            float l = length(n - u.ripple.xyz);
            float time = u.view.z;
            d += u.wobble.w * (sin(n.x * 2.6 + time * 0.9) * sin(n.y * 2.2 - time * 0.7)
                + 0.6 * sin(n.z * 3.1 + n.y * 1.7 + time * 1.1));
            d += u.gold.z * sin(l * 13.0 - u.ripple.w) * exp(-l * 0.75);
            return d;
        }

        float3 normalAt(float3 p) {
            float e = 0.003;
            float3 a = float3(1.0, -1.0, -1.0);
            float3 b = float3(-1.0, -1.0, 1.0);
            float3 c = float3(-1.0, 1.0, -1.0);
            float3 d = float3(1.0, 1.0, 1.0);
            return normalize(a * distanceTo(p + a * e) + b * distanceTo(p + b * e)
                + c * distanceTo(p + c * e) + d * distanceTo(p + d * e));
        }

        // A rounded window of light: an even middle and a crisp edge.
        float softbox(float3 r, float3 l, float w, float h, float e) {
            float3 x = normalize(cross(float3(0.0, 1.0, 0.0), l));
            float3 y = cross(l, x);
            float z = dot(r, l);
            if (z < 0.05) { return 0.0; }
            float2 k = float2(dot(r, x) / (w + e), dot(r, y) / (h + e)) / z;
            k = k * k;
            float d = dot(k, k);
            return exp(-d * d * 0.9);
        }

        float3 coinShade(float3 n, float3 rd) {
            float d = unit(dot(n, sun()) * 0.5 + 0.5);
            float3 r = reflect(rd, n);
            return mix(float3(0.70, 0.42, 0.06), float3(1.0, 0.80, 0.30), d)
                + float3(1.0, 0.9, 0.6) * (softbox(r, sun(), 0.5, 0.5, 0.5) * 0.35);
        }

        // Where a ray meets the coin (x: the distance, 1000 for a miss; yzw: the normal).
        float4 coinHit(float3 ro, float3 rd, float radius) {
            if (u.coin.w < 0.02) { return float4(1000.0, 0.0, 1.0, 0.0); }
            float3 o = ro - u.coin.xyz;
            float R = radius * u.coin.w;
            float H = 0.045 * u.coin.w;
            float3 n = u.coinNormal.xyz;
            float dn = dot(rd, n);
            float best = 1000.0;
            float3 nn = n;
            float s = dn > 0.0 ? -1.0 : 1.0;
            if (abs(dn) > 0.001) {
                float t = (s * H - dot(o, n)) / dn;
                float3 h = o + rd * t;
                float3 f = h - n * dot(h, n);
                float rr = length(f) / R;
                if (t > 0.0 && rr < 1.0) {
                    best = t;
                    nn = n * s;
                    float e = ease(0.80, 0.76, rr) - ease(0.86, 0.82, rr);
                    if (rr > 0.001) { nn = normalize(nn + f * (e * 0.8 / (rr * R))); }
                }
            }
            float3 od = o - n * dot(o, n);
            float3 dd = rd - n * dn;
            float a = dot(dd, dd);
            float b = dot(od, dd);
            float c = dot(od, od) - R * R;
            float disc = b * b - a * c;
            if (disc > 0.0 && a > 0.0001) {
                float t = (-b - sqrt(disc)) / a;
                float3 h = o + rd * t;
                if (t > 0.0 && t < best && abs(dot(h, n)) < H) {
                    best = t;
                    nn = (h - n * dot(h, n)) / R;
                }
            }
            return float4(best, nn);
        }

        // The rim of light: one side brighter, drifting slowly round, as today's Ten has it.
        float crest(float2 s) {
            float a = atan2(s.y, s.x) + 2.15 + u.view.z * 0.25;
            float c = 0.5 + 0.5 * cos(a);
            return 0.22 + 0.78 * c * c * c;
        }

        // What every body's `shade` starts from.
        GlassLook lookAt(float3 p, float3 n, float3 rd) {
            GlassLook k;
            k.ndv = unit(dot(n, -rd));
            k.e = 1.0 - k.ndv;
            k.sn = float2(dot(n, u.cameraX.xyz), dot(n, u.cameraY.xyz));
            k.cr = crest(k.sn);
            k.q = toBody(p);
            k.dir = normalize(k.q);
            float3 oc = middle() - p;
            k.chord = max(dot(oc, rd), 0.0);
            float3 closest = oc - rd * k.chord;
            k.b2 = dot(closest, closest);
            float3 away = k.dir - u.touch.xyz;
            k.touch = u.touch.w * exp(-dot(away, away) * 7.0);
            return k;
        }

        float3 middle() {
            return float3(u.base.x + u.shape.z * 0.36, u.base.y + CENTER * (1.0 + u.shape.x),
                          u.base.z + u.shape.w * 0.36);
        }

        float square(float x) { return x * x; }

        float3 screenBlend(float3 c, float3 k) {
            float3 white = float3(1.0, 1.0, 1.0);
            return white - (white - min(c, white)) * (white - min(k, white * 0.92));
        }

        // Over the glass of the drop and the bowl: a coin inside, the highlight, the edge.
        float4 glaze(float3 c, float3 p, float3 n, float3 rd, GlassLook k) {
            float dark = u.options.x;
            float3 tone0 = u.tone0.xyz;
            float3 tone1 = u.tone1.xyz;
            float3 white = float3(1.0, 1.0, 1.0);
            float e = k.e;
            float cr = k.cr;
            float2 sn = k.sn;
            float chord = k.chord;

            // The coin inside.
            float4 ch = coinHit(p, rd, 0.27);
            if (ch.x < chord * 2.0) {
                c = mix(c, coinShade(ch.yzw, rd), exp(-ch.x * 0.30) * 0.95);
                alpha = max(alpha, 0.96);
            }

            // The highlight: a window above, a thin strip at the side.
            float3 r = reflect(rd, n);
            float h1 = softbox(r, sun(), 0.20, 0.11, 0.05) * 0.88
                + softbox(r, normalize(float3(-0.80, 0.10, 0.35)), 0.05, 0.42, 0.06) * 0.22;
            h1 = min(h1, 0.92) * u.gold.w;
            c = (white * h1 + c * (alpha * (1.0 - h1))) / max(h1 + alpha * (1.0 - h1), 0.001);
            alpha = h1 + alpha * (1.0 - h1);

            // The edge: thin and coloured on white, light on black.
            float3 rim = mix(tone1, white, 0.40);
            float3 hot = mix(rim, white, 0.60);
            float3 onWhite = mix(tone0, tone1, 0.5 + 0.5 * dot(sn, float2(0.6, 0.8))) * 0.92;
            float3 edge = mix(onWhite, mix(rim, hot, cr), max(dark, cr * 0.35));
            float la = ease(0.74, 0.90, e) * mix(0.62, 0.35 + 0.65 * cr, dark) + pow(e, 2.6) * 0.22;
            la = min(la, 1.0);
            c = (edge * la + c * (alpha * (1.0 - la))) / max(la + alpha * (1.0 - la), 0.001);
            return float4(c, la + alpha * (1.0 - la));
        }

        // `src` (straight colour, opacity) over a premultiplied `dst`.
        float4 over(float4 dst, float3 src, float a) {
            return float4(dst.xyz * (1.0 - a) + src * a, dst.w * (1.0 - a) + a);
        }
