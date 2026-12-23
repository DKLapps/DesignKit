//
//  CreatureDrop.metal
//  DesignKit
//
//  The Drop: clear glass with soft lights and the swarm inside.
//

#define BODY 0
#define BODY_SPACE creature_drop
#define BODY_NAME(part) creatureDrop##part
#include "CreatureGlassHead.h"

#define REACH 1.62
#define STEPS 30

        float distanceTo(float3 p) {
            float3 q = toBody(p);
            float r = length(q);
            return r - 1.0 - softness(q / max(r, 0.0001));
        }

        // The glass at `p`: straight colour and opacity.
        float4 shade(float3 p, float3 n, float3 rd) {
            float dark = u.options.x;
            float time = u.view.z;
            float3 tone0 = u.tone0.xyz;
            float3 tone1 = u.tone1.xyz;
            float3 tone2 = u.tone2.xyz;
            float3 tone3 = u.tone3.xyz;
            float3 white = float3(1.0, 1.0, 1.0);
            GlassLook k0 = lookAt(p, n, rd);
            float e = k0.e;
            float2 sn = k0.sn;
            float3 q = k0.q;
            float3 dir = k0.dir;
            float b2 = k0.b2;

            // Three rays behind each pixel: red, green and blue bend by their own amount, hence
            // the rainbow edge. Clear glass: the colour lives only in the lights inside.
            float page = 1.0 - dark;
            float3 cover = float3(0.0, 0.0, 0.0);
            float3 light = float3(0.0, 0.0, 0.0);
            bool splits = u.options.y > 2.0;
            for (int k = 0; k < 3; k++) {
                if (!splits && k != 1) { continue; }
                float eta = k == 0 ? 0.785 : (k == 1 ? 0.765 : 0.742);
                float3 rr = refract(rd, n, eta);
                float3 dq = normalize(toBody(p + rr * 0.1) - q);
                float weights = 0.0;
                float3 colours = float3(0.0, 0.0, 0.0);
                float open = 1.0;
                for (int i = 0; i < 7; i++) {
                    float4 lamp = u.lights[i];
                    if (lamp.w < 0.01) { continue; }
                    float3 bo = lamp.xyz - q;
                    float t = max(dot(bo, dq), 0.0);
                    float3 cq = bo - dq * t;
                    float d2 = length(cq);
                    float soft = 0.05 + 0.24 * unit(t * 0.55);
                    float a = ease(lamp.w + soft * 0.35, lamp.w - soft, d2);
                    float w = a * exp(-t * 3.2) + 0.00001;
                    float3 tone = i == 1 || i == 5 ? tone1 : (i == 2 ? tone2 : (i == 3 ? tone3 : tone0));
                    // Lighter in its middle, denser towards its edge.
                    float inside = ease(lamp.w, 0.0, d2) * 0.85;
                    float3 v = mix(tone * mix(0.92, 0.82, dark), min(tone * 1.12 + white * 0.20, white), inside);
                    colours += v * w;
                    weights += w;
                    open *= 1.0 - a * mix(0.70, 0.90, dark);
                }
                float3 seen = colours / max(weights, 0.0001);
                if (!splits) {
                    cover = white * (1.0 - open);
                    light = seen;
                } else if (k == 0) {
                    cover.x = 1.0 - open;
                    light.x = seen.x;
                } else if (k == 1) {
                    cover.y = 1.0 - open;
                    light.y = seen.y;
                } else {
                    cover.z = 1.0 - open;
                    light.z = seen.z;
                }
            }
            // Behind the face the lights are softer, so the eyes read.
            float2 fz = float2(dir.x * 1.12, (dir.y - 0.04) * 1.9);
            float f2 = dot(fz, fz);
            float calm = exp(-f2 * f2 * 1.2) * ease(0.0, 0.5, dir.z);
            cover *= 1.0 - calm * mix(0.80, 0.74, dark);
            float A = max(cover.x, max(cover.y, cover.z));
            float3 c = (light * cover + (white * A - cover) * page) / max(A, 0.001);
            // The coin's golden wave.
            float gd = (sqrt(b2) - u.gold.x) * 5.0;
            float wave = exp(-gd * gd) * u.gold.y * 0.8;
            c = mix(c, float3(1.0, 0.78, 0.30), wave / max(wave + A, 0.001));
            A = A + wave * (1.0 - A);
            // The wall: mother of pearl, thicker towards the edge, kept to the mood's colours.
            float ang = atan2(sn.y, sn.x);
            float3 film = white * 0.5 + cos((float3(0.02, 0.36, 0.68)
                + white * (e * 0.85 + 0.12 * sin(ang * 2.0 + time * 0.35))) * 6.2832) * 0.5;
            float3 pearl = mix(mix(tone0, tone1, 0.5 + 0.5 * sn.y), film, mix(0.42, 0.14, dark));
            pearl = mix(pearl, tone2, ease(0.2, 0.9, dot(sn, float2(-0.8, -0.2))) * 0.45);
            pearl = mix(pearl, white, mix(0.35, 0.10, dark));
            float wa = mix(0.10, 0.13, dark) + mix(0.40, 0.30, dark) * ease(0.20, 0.85, e);
            c = c * (1.0 - wa * 0.75) + pearl * (wa * 0.75);
            c = (c * A + pearl * (wa * (1.0 - A))) / max(A + wa * (1.0 - A), 0.001);
            A = A + wa * (1.0 - A);
            // The light band of thick glass, and the light it gathers below.
            float bd = (e - 0.52) * 6.5;
            float band = exp(-bd * bd);
            float lb = band * (0.30 + 0.45 * ease(-0.2, 0.9, sn.y)
                + 0.45 * ease(0.1, 0.9, dot(sn, float2(0.55, -0.83)))) * mix(0.85, 0.42, dark);
            float2 cp = sn - float2(0.36, -0.55);
            lb += exp(-dot(cp, cp) * 6.0) * 0.42;
            lb = min(lb, 0.92);
            float3 lbc = mix(tone1, white, mix(0.86, 0.45, dark));
            c = (lbc * lb + c * (A * (1.0 - lb))) / max(lb + A * (1.0 - lb), 0.001);
            A = lb + A * (1.0 - lb);
            alpha = A;

            return glaze(c, p, n, rd, k0);
        }

#include "CreatureGlassTail.h"
