//
//  CreatureSpark.metal
//  DesignKit
//
//  The Spark: a living flame, no glass.
//

#define BODY 3
#define BODY_SPACE creature_spark
#define BODY_NAME(part) creatureSpark##part
#include "CreatureGlassHead.h"

#define REACH 1.95
#define STEPS 52

    float tongue(float3 p, float3 a, float3 b, float bow, float r) {
        float3 ab = b - a;
        float h = clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0);
        float3 c = a + ab * h + float3(bow * 4.0 * h * (1.0 - h), 0.0, 0.0);
        return length(p - c) - r * (1.0 - h) * (1.0 - 0.35 * h) - 0.018;
    }

    // The nearer of two shapes, run together over `k`.
    float join(float a, float b, float k) {
        float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
        return mix(b, a, h) - k * h * (1.0 - h);
    }

    float distanceTo(float3 p) {
        float3 q = toBody(p);
        // A round body, and over it a tongue in four pieces that sway one after another.
        float T = u.view.z;
        float lv = 1.0 + 10.0 * u.wobble.w;
        q = (q + float3(0.0, 0.30, 0.0)) / 0.92;
        float2 w1 = float2(sin(T * 2.6 - 1.4), cos(T * 2.1 - 1.0)) * 0.07 * lv;
        float2 w2 = float2(sin(T * 2.6 - 2.7), cos(T * 2.1 - 2.2)) * 0.13 * lv;
        float2 w3 = float2(sin(T * 2.6 - 3.9), cos(T * 2.1 - 3.2)) * 0.18 * lv;
        float r4 = length(q);
        // The mood sets the height: low asleep, flaring up on a celebration. Low, it is an
        // ember's flame: a small body and one tip that droops, no side tongues.
        float H = u.options.z;
        float low = unit((0.86 - H) * 4.0);
        // Under a hat the tongue is pressed down (tone0.w) and keeps to the middle (tone1.w).
        float under = u.tone0.w;
        float loose = 1.0 - u.tone1.w;
        w1 *= 0.4 + 0.6 * loose;
        w2 *= 0.4 + 0.6 * loose;
        w3 *= 0.4 + 0.6 * loose;
        float droop = low * 0.10 * loose;
        float d4 = length(q + float3(0.0, 0.10 * low, 0.0)) - 0.80 + 0.10 * low - softness(q / max(r4, 0.0001)) * 0.8;
        float grow = (H + 0.16 * low) * (1.0 + 0.06 * sin(T * 3.7) + clamp(u.shape.x, -0.3, 0.10) * 0.9)
            * (1.0 - 0.55 * under);
        d4 = join(d4, length(q - float3(w1.x - 0.05 * loose, 0.34 + 0.24 * H, w1.y)) - 0.50 + 0.20 * low, 0.30);
        d4 = join(d4, length(q - float3(w2.x + (0.12 * H - 0.05 * low) * loose, 0.28 + 0.66 * grow, w2.y)) - 0.27 + 0.05 * low, 0.32);
        d4 = join(d4, length(q - float3(w3.x + 0.07 * H * loose + droop * 0.8, 0.32 + 0.88 * grow, w3.y)) - 0.13, 0.32);
        d4 = join(d4, length(q - float3(w3.x * 1.3 - 0.06 * H * loose + droop * 1.6, 0.32 + 1.08 * grow, w3.y)) - 0.035, 0.26);
        // The side tongues: a tall one on the left, a low one on the right, each to a point.
        float f1 = 0.5 + 0.5 * sin(T * 3.1);
        float f2 = 0.5 + 0.5 * sin(T * 2.7 + 2.4);
        float side = (1.0 - low) * (1.0 - 0.45 * under);
        d4 = join(d4, tongue(q, float3(-0.50 + 0.16 * low, 0.12, 0.10),
            float3(-0.60 - 0.05 * f1 + 0.24 * low, 0.12 + (0.74 + 0.14 * f1) * H * side, 0.10), -0.10,
            0.25 - 0.10 * low), 0.16);
        d4 = join(d4, tongue(q, float3(0.56 - 0.22 * low, 0.02, 0.12),
            float3(0.76 + 0.03 * f2 - 0.42 * low, 0.06 + (0.46 + 0.12 * f2) * H * side, 0.12), 0.07,
            0.23 - 0.10 * low), 0.16);
        return d4 * 0.80;
    }

    // Straight colour and opacity at `p`.
    float4 shade(float3 p, float3 n, float3 rd) {
        float dark = u.options.x;
        float3 tone0 = u.tone0.xyz;
        float3 tone1 = u.tone1.xyz;
        float3 tone2 = u.tone2.xyz;
        float3 tone3 = u.tone3.xyz;
        float3 white = float3(1.0, 1.0, 1.0);
        GlassLook k0 = lookAt(p, n, rd);
        float e = k0.e;
        float2 sn = k0.sn;
        float3 q = k0.q;
        float chord = k0.chord;
        float b2 = k0.b2;
        float touch = k0.touch;
        float3 hotc = mix(tone1, white, 0.45);
        float3 c;
        // No glass: it glows by itself, and its edges are soft.
        float h = q.y + 0.30;
        float3 kc = float3(u.base.x + u.shape.z * 0.25, u.base.y + 0.88 * (1.0 + u.shape.x), u.base.z
            + u.shape.w * 0.25) - p;
        float kt = dot(kc, rd);
        float3 kv = kc - rd * kt;
        kv.y *= kv.y < 0.0 ? 0.62 : 1.15;
        float hotv = exp(-dot(kv, kv) * mix(2.4, 2.7, dark));
        // Streams run up through it.
        float run = sin(q.x * 5.5 + 1.6 * sin(q.y * 2.6 - u.view.z * 4.2) + q.z * 2.0)
            * sin(q.y * 3.2 - u.view.z * 6.0 + q.x * 2.0);
        c = mix(tone0, tone2, ease(-0.2, 1.15, h + run * 0.10));
        c = mix(c, tone1, ease(0.55, 1.45, h) * 0.65);
        c = mix(c, c * 0.62, ease(-0.35, -0.95, h) * mix(0.6, 0.4, dark));
        c = mix(c, mix(tone3, white, 0.70), unit(hotv * (0.92 + 0.10 * run) * u.options.w * 1.05));
        c = screenBlend(c, tone1 * unit(run) * 0.22 * ease(-0.4, 0.9, h));
        c = screenBlend(c, hotc * touch * 0.65);
        float gwv = exp(-square((sqrt(b2) - u.gold.x) * 3.0)) * u.gold.y;
        c = mix(c, float3(1.0, 0.80, 0.30), unit(gwv));
        // The edge: thin, in the mood's colours, and straight into the air.
        c = mix(c, mix(tone0, tone1, 0.5 + 0.5 * sn.y), ease(0.35, 0.95, e) * 0.62);
        alpha = 1.0 - ease(0.55, 1.0, e) * 0.62;
        alpha *= 1.0 - 0.35 * ease(0.85, 1.55, h);
        float4 ck = coinHit(p, rd, 0.27);
        if (ck.x < chord * 2.0) { c = mix(c, coinShade(ck.yzw, rd), 0.9); }
        return float4(c, alpha);
    }

#include "CreatureGlassTail.h"
