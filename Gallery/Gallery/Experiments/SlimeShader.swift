//
//  SlimeShader.swift
//  DesignKit Gallery
//
//  The probe's slime: a heavy dome of jelly that has run over the floor, a soft light and bubbles
//  inside.
//

enum SlimeShader {
    /// What the slime's source adds to `DropShader`.
    static let body = #"""
    #define REACH 1.95
    #define STEPS 52

        float ellipsoid(float3 p, float3 r) {
            float a = length(p / r);
            return a * (a - 1.0) / max(length(p / (r * r)), 0.001);
        }

        // The nearer of two shapes, run together over `k`.
        float join(float a, float b, float k) {
            float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
            return mix(b, a, h) - k * h * (1.0 - h);
        }

        float distanceTo(float3 p) {
            float3 q = toBody(p);
            // A dome on a wide soft foot that has run over the floor.
            float a5 = atan2(q.z, q.x);
            float r5 = max(length(q), 0.0001);
            float sk = 0.07 * sin(a5 * 5.0 + 0.6) + 0.05 * sin(a5 * 3.0 - 1.0) + 0.03 * sin(a5 * 8.0 + 2.0);
            float d1 = ellipsoid(q - float3(0.0, -0.47, 0.0), float3(1.00, 1.04, 0.93));
            float d2 = ellipsoid(q - float3(0.0, -0.94, 0.0), float3(1.07 + sk * 0.8, 0.150, 0.99 + sk * 0.8));
            float d5 = join(d1, d2, 0.20) - softness(q / r5) * 0.75;
            float fl = -(q.y + 1.055);
            return max(d5, fl) * 0.80;
        }

        // Straight colour and opacity at `p`.
        float4 shade(float3 p, float3 n, float3 rd) {
            float dark = u.options.x;
            float3 tone0 = u.tone0.xyz;
            float3 tone1 = u.tone1.xyz;
            float3 tone2 = u.tone2.xyz;
            float3 tone3 = u.tone3.xyz;
            float3 white = float3(1.0, 1.0, 1.0);
            DropLook k0 = lookAt(p, n, rd);
            float ndv = k0.ndv;
            float e = k0.e;
            float cr = k0.cr;
            float3 q = k0.q;
            float chord = k0.chord;
            float b2 = k0.b2;
            float touch = k0.touch;
            float3 hotc = mix(tone1, white, 0.45);
            float3 c;
            // Thick jelly: lighter where it is thin, a soft light low inside, bubbles in the depth.
            float g5 = q.y + 1.06;
            float th = unit(chord * 0.95);
            float3 lite = mix(tone1, white, 0.18);
            c = mix(lite, tone0, ease(0.05, 0.95, th) * 0.85);
            c = mix(c, tone0 * 0.72, ease(0.7, 1.55, g5) * 0.35 * th);
            float3 kc = float3(u.base.x, u.base.y + 0.34, u.base.z + 0.05) - p;
            float kt = max(dot(kc, rd), 0.0);
            float3 kv = kc - rd * kt;
            float glow = exp(-dot(kv * float3(0.8, 1.35, 0.8), kv * float3(0.8, 1.35, 0.8)) * 2.6);
            c = screenBlend(c, mix(tone2, white, 0.15) * glow * (0.42 + 0.30 * u.options.w));
            float3 rr = refract(rd, n, 0.78);
            float3 dq = normalize(toBody(p + rr * 0.1) - q);
            for (int i = 0; i < 7; i++) {
                float4 bl = u.lights[i];
                if (bl.w < 0.005) { continue; }
                float3 bo = bl.xyz - q;
                float t = dot(bo, dq);
                if (t < 0.0) { continue; }
                float3 cq = bo - dq * t;
                float rb = length(cq) / bl.w;
                if (rb > 1.1) { continue; }
                float far = exp(-t * 0.9);
                float ringb = ease(0.55, 0.92, rb) * ease(1.06, 0.96, rb);
                c = screenBlend(c, mix(tone3, white, 0.55) * (ringb * 0.60 + 0.10 * ease(1.0, 0.2, rb)) * far);
                float2 hb = float2(dot(cq, u.cameraX.xyz) + 0.35 * bl.w, dot(cq, u.cameraY.xyz) + 0.38
                    * bl.w) / bl.w;
                c = screenBlend(c, white * exp(-dot(hb, hb) * 22.0) * 0.85 * far);
            }
            float gwv = exp(-square((sqrt(b2) - u.gold.x) * 3.4)) * u.gold.y;
            c = mix(c, float3(1.0, 0.80, 0.30), unit(gwv * 0.85));
            c = screenBlend(c, hotc * touch * 0.45);
            float4 ck = coinHit(p, rd, 0.27);
            if (ck.x < chord * 2.2 + 0.2) { c = mix(c, coinShade(ck.yzw, rd), exp(-ck.x * 0.9) * 0.95); }
            // Wet skin: a window, a strip at each side, the floor's shine, a light edge.
            float3 r5 = reflect(rd, n);
            float h5 = softbox(r5, sun(), 0.22, 0.13, 0.05) * 0.86
                + softbox(r5, normalize(float3(0.75, 0.35, 0.40)), 0.05, 0.22, 0.05) * 0.34
                    + softbox(r5, normalize(float3(-0.80, -0.05, 0.45)), 0.05, 0.30, 0.06) * 0.26;
            float skirt = ease(0.42, 0.12, g5);
            h5 += skirt * pow(unit(dot(n, normalize(float3(-0.25, 0.90, 0.36)))), 26.0) * 0.75;
            c = screenBlend(c, lite * pow(e, 2.2) * mix(0.55, 0.75, dark));
            c = screenBlend(c, mix(mix(tone3, white, 0.5), tone1, dark * 0.8) * ease(0.72, 0.95, e)
                * (0.25 + 0.45 * cr));
            c = mix(c, white, min(h5, 0.92) * u.gold.w);
            alpha = mix(mix(0.82, 0.94, dark), 0.97, ease(0.0, 0.7, th));
            alpha = max(alpha - 0.16 * skirt * (1.0 - ndv) * (1.0 - dark), 0.5);
            return float4(c, max(alpha, min(h5, 0.9)));
        }

    """#
}
