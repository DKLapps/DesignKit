//
//  CreatureAquarium.metal
//  DesignKit
//
//  The Aquarium: a round bowl with water, weeds, sand and a goldfish.
//

#define BODY 1
#define BODY_SPACE creature_aquarium
#define BODY_NAME(part) creatureAquarium##part
#include "CreatureGlassHead.h"

#define REACH 1.95
#define STEPS 52

        // The lights here: 0 the fish (place, size), 1 its way and its tail's phase, 2 the water (level,
        // tilt x and z, waves), 3 to 6 the coins on the sand (x, z, 0, how far each is there).
        float fishMap(float3 p, thread float &part) {
            float3 f = u.lights[1].xyz;
            float3 s = normalize(cross(float3(0.0, 1.0, 0.0), f));
            float3 v = cross(f, s);
            float3 o = (p - u.lights[0].xyz) / u.lights[0].w;
            float3 l = float3(dot(o, f), dot(o, v), dot(o, s));
            float back = ease(0.08, -0.45, l.x);
            l.z += sin(l.x * 6.0 + u.lights[1].w) * 0.10 * back;
            float body = (length(l / float3(0.245, 0.175, 0.135)) - 1.0) * 0.135;
            // The tail: two soft lobes; a fin on the back, one on each side.
            float2 h = float2(l.x + 0.36, abs(l.y) - 0.085);
            h = float2(0.80 * h.x - 0.60 * h.y, 0.60 * h.x + 0.80 * h.y);
            float tail = max((length(h / float2(0.17, 0.075)) - 1.0) * 0.075, abs(l.z) - 0.014);
            float2 k = float2(l.x + 0.05, l.y - 0.165);
            k = float2(0.94 * k.x + 0.34 * k.y, 0.94 * k.y - 0.34 * k.x);
            float fin = max((length(k / float2(0.13, 0.075)) - 1.0) * 0.075, abs(l.z) - 0.013);
            float3 pf = float3(l.x - 0.00, l.y + 0.07, abs(l.z) - 0.135);
            float pec = (length(pf / float3(0.075, 0.045, 0.040)) - 1.0) * 0.035;
            float fins = min(min(tail, fin), pec);
            part = fins < body ? 1.0 : 0.0;
            return min(body, fins) * u.lights[0].w * 0.80;
        }

        float3 fishShade(float3 p, float3 rd) {
            float3 white = float3(1.0, 1.0, 1.0);
            float g;
            float e = 0.006;
            float d = fishMap(p, g);
            float part = g;
            float3 n = normalize(float3(fishMap(p + float3(e, 0.0, 0.0), g) - d,
                fishMap(p + float3(0.0, e, 0.0), g) - d, fishMap(p + float3(0.0, 0.0, e), g) - d));
            float3 f = u.lights[1].xyz;
            float3 s = normalize(cross(float3(0.0, 1.0, 0.0), f));
            float3 v = cross(f, s);
            float3 o = (p - u.lights[0].xyz) / u.lights[0].w;
            float3 l = float3(dot(o, f), dot(o, v), dot(o, s));
            float3 c = mix(float3(1.0, 0.93, 0.80), float3(1.0, 0.50, 0.10), ease(-0.12, 0.03, l.y));
            c = mix(c, float3(1.0, 0.36, 0.10), ease(0.03, 0.15, l.y) * 0.6);
            // A white stripe, and a tail that ends light.
            c = mix(c, float3(1.0, 0.97, 0.92), ease(0.040, 0.018, abs(l.x - 0.035)) * 0.85 * (1.0 - part));
            c = mix(c, mix(float3(1.0, 0.52, 0.14), float3(1.0, 0.86, 0.60), ease(-0.25, -0.50, l.x)), part);
            float li = 0.62 + 0.38 * unit(n.y * 0.6 + 0.5);
            c *= li;
            c += white * pow(unit(dot(reflect(rd, n), float3(-0.3, 0.85, 0.42))), 22.0) * 0.45;
            float2 ey = float2(l.x - 0.135, l.y - 0.035);
            float ed = length(ey);
            if (part < 0.5) {
                c = mix(c, white, ease(0.052, 0.042, ed));
                c = mix(c, float3(0.05, 0.05, 0.12), ease(0.036, 0.028, ed));
                c = mix(c, white, ease(0.013, 0.007, length(ey - float2(0.008, 0.012))));
            }
            return c;
        }

        float waterAt(float2 x) {
            return u.lights[2].x + u.lights[2].y * x.x + u.lights[2].z * x.y
            + u.lights[2].w * sin(length(x) * 14.0 - u.view.z * 9.0) + 0.006 * sin(x.x * 7.0 + u.view.z * 1.9)
                * sin(x.y * 6.0 - u.view.z * 1.4);
        }

        float sandAt(float x, float z) {
            return -0.60 + 0.04 * sin(x * 3.0 + 0.8) + 0.02 * sin(x * 7.0) + 0.02
            * sin(z * 4.0);
        }

        // What is in the bowl along q + d t, up to tEnd: straight colour and opacity.
        float4 tank(float3 q, float3 d, float tEnd) {
            float dark = u.options.x;
            float3 tone0 = u.tone0.xyz;
            float3 tone1 = u.tone1.xyz;
            float3 white = float3(1.0, 1.0, 1.0);
            float den = d.y - u.lights[2].y * d.x - u.lights[2].z * d.z;
            float lv = waterAt(q.xz) - q.y;
            bool wet = lv > 0.0;
            float tw = abs(den) > 0.0001 ? lv / den : -1.0;
            float ta = wet ? 0.0 : (tw > 0.0 ? tw : 99.0);
            float tb = wet && tw > 0.0 ? min(tw, tEnd) : tEnd;
            float wl = max(tb - ta, 0.0);
            float3 m = q + d * min(ta + wl * 0.5, tEnd);
            float deep = ease(0.55, -0.75, m.y);
            float3 w1 = mix(mix(tone1, white, 0.62), mix(tone1, tone0, 0.35) * 0.62, dark);
            float3 w2 = mix(mix(tone1, tone0, 0.35), tone0 * 0.40, dark);
            float3 wc = mix(w1, w2, deep * 0.75);
            float wa = (1.0 - exp(-wl * mix(0.62, 0.95, dark))) * mix(0.80, 0.88, dark);
            float4 r = float4(wc, wa);
            // Rays of light in the water.
            float ray = sin(m.x * 5.0 + m.y * 2.0 + u.view.z * 0.5)
                * sin(m.x * 8.3 + m.y * 3.1 - u.view.z * 0.37);
            r = float4(mix(r.xyz, white, unit(ray) * 0.16 * ease(-0.6, 0.5, m.y) * step(0.02, wl)), r.w);

            // Layers from the far to the near: sand, weeds, fish.
            float ts = -1.0;
            float3 cs = float3(0.0);
            float3 g = q;
            if (q.y < sandAt(q.x, q.z)) {
                ts = 0.0;
            } else if (q.y + d.y * tEnd < -0.50) {
                // The hill is low and the ray nearly level with it: walk along, then close in.
                float t0 = 0.0;
                float t1 = tEnd;
                for (int i = 1; i <= 12; i++) {
                    float t = tEnd * float(i) / 12.0;
                    float3 x = q + d * t;
                    if (x.y < sandAt(x.x, x.z)) {
                        t1 = t;
                        ts = t;
                        break;
                    }
                    t0 = t;
                }
                if (ts > 0.0) {
                    for (int i = 0; i < 5; i++) {
                        float t = 0.5 * (t0 + t1);
                        float3 x = q + d * t;
                        if (x.y < sandAt(x.x, x.z)) t1 = t; else t0 = t;
                    }
                    ts = t1;
                    g = q + d * ts;
                }
            }
            if (ts >= 0.0) {
                float gr = fract(sin(dot(floor(g.xz * 60.0) + float2(floor(g.y * 60.0)), float2(12.99, 78.23)))
                    * 43758.5);
                cs = mix(float3(1.0, 0.88, 0.66), float3(0.93, 0.74, 0.46), 0.5 + 0.5
                    * sin(g.x * 9.0 + g.z * 7.0)) * (0.88 + 0.16 * gr);
                cs *= mix(1.0, 0.70, dark) * (ts > 0.0 ? 1.0 : 0.86 + 0.14 * ease(-0.95, -0.6, g.y));
                // The shadows of the coins that lie there.
                for (int i = 3; i < 7; i++) {
                    float4 k = u.lights[i];
                    if (k.w < 0.01) { continue; }
                    float2 o = g.xz - k.xy;
                    cs *= 1.0 - 0.38 * k.w * exp(-dot(o * float2(1.0, 0.8), o * float2(1.0, 0.8)) * 34.0);
                }
            }
            // The coins: they stand half sunk in the sand, so they show from the side.
            float tc = -1.0;
            float3 cm = float3(0.0);
            for (int i = 3; i < 7; i++) {
                float4 k = u.lights[i];
                if (k.w < 0.01) { continue; }
                float3 C = float3(k.x, -0.50 - 0.02 * float(i - 3), k.y);
                float3 N = normalize(float3(i == 4 || i == 5 ? 0.45 : -0.35, 0.42, 0.85));
                float dn = dot(d, N);
                if (abs(dn) < 0.05) { continue; }
                for (int s = 0; s < 2; s++) {
                    float t = dot(C - N * 0.035 * float(s) - q, N) / dn;
                    if (t < 0.0 || t > tEnd || (ts >= 0.0 && t > ts) || (tc >= 0.0 && t > tc)) { continue; }
                    float3 x = q + d * t - C + N * 0.035 * float(s);
                    float rr = length(x) / (0.150 * k.w);
                    if (rr > 1.0) { continue; }
                    float ring = ease(0.70, 0.77, rr) - ease(0.84, 0.90, rr);
                    float3 gold = mix(float3(0.95, 0.62, 0.12), float3(1.0, 0.88, 0.44),
                        unit(0.45 + (x.y - x.x) * 3.0));
                    cm = s == 1 ? float3(0.66, 0.38, 0.05) : gold * (1.0 - 0.22 * ring)
                        * (1.0 - 0.30 * ease(0.90, 1.0, rr));
                    tc = t;
                }
            }
            // Weeds: five blades sway by the back wall.
            float tg = -1.0;
            float3 cg = float3(0.0);
            float ag = 0.0;
            for (int i = 0; i < 5; i++) {
                float fi = float(i);
                float3 b = float3(i < 2 ? -0.62 + fi * 0.15 : 0.40 + (fi - 2.0) * 0.13, -0.66, i < 2 ? -0.22
                    + fi * 0.10 : -0.18 - (fi - 3.0) * 0.12);
                float H = i == 0 ? 0.78 : (i == 1 ? 0.50 : (i == 2 ? 0.58 : (i == 3 ? 0.92 : 0.46)));
                // Where the ray is at the blade's depth.
                float t = abs(d.z) > 0.001 ? (b.z - q.z) / d.z : -1.0;
                if (t < 0.0 || t > tEnd) { continue; }
                float3 x = q + d * t;
                float y = (x.y - b.y) / H;
                if (y < 0.0 || y > 1.0) { continue; }
                float bend = sin(u.view.z * 1.1 + fi * 1.9 + y * 2.2) * 0.10 * y + u.lights[2].y * 0.5 * y * y
                    + 0.05 * sin(y * 9.0 + fi);
                float wd = 0.052 * (1.0 - y * y * 0.85) * (0.8 + 0.2 * sin(y * 20.0 + fi));
                float dx = x.x - b.x - bend;
                float a = ease(wd, wd * 0.72, abs(dx));
                if (a > 0.01 && waterAt(x.xz) > x.y) {
                    float3 cc = mix(float3(0.10, 0.62, 0.42), float3(0.62, 0.92, 0.42), y)
                        * (dx > 0.0 ? 1.0 : 0.82) * mix(1.0, 0.72, dark);
                    cg = mix(cg, cc, a);
                    ag = max(ag, a);
                    tg = tg < 0.0 ? t : min(t, tg);
                }
            }
            float tf = -1.0;
            float af = 0.0;
            float3 cf = float3(0.0);
            float3 fo = u.lights[0].xyz - q;
            float fc2 = max(dot(fo, d), 0.0);
            float R = 0.56 * u.lights[0].w;
            if (dot(fo - d * fc2, fo - d * fc2) < R * R) {
                float t = max(fc2 - R, 0.0);
                float pt;
                float close = 1.0;
                float at = t;
                for (int i = 0; i < 26; i++) {
                    float x = fishMap(q + d * t, pt);
                    if (x < close) {
                        close = x;
                        at = t;
                    }
                    if (x < 0.002) { break; }
                    t += x;
                    if (t > fc2 + R) { break; }
                }
                // A soft edge: a ray that nearly met the fish is a little orange too.
                af = ease(0.013, 0.002, close);
                if (af > 0.01) {
                    tf = at;
                    cf = fishShade(q + d * at, d);
                }
            }
            for (int i = 0; i < 4; i++) {
                float t = max(max(ts, tc), max(tg, tf));
                if (t < 0.0) { break; }
                float3 lc;
                float la;
                if (t == ts) {
                    lc = cs;
                    la = 1.0;
                    ts = -1.0;
                } else if (t == tc) {
                    lc = cm;
                    la = 1.0;
                    tc = -1.0;
                } else if (t == tg) {
                    lc = cg;
                    la = ag * 0.94;
                    tg = -1.0;
                } else {
                    lc = cf;
                    la = af;
                    tf = -1.0;
                }
                float seen = max(min(t, tb) - ta, 0.0);
                lc = mix(lc, wc, (1.0 - exp(-seen * 0.42)) * 0.75);
                r = float4(mix(r.xyz, lc, la), r.w + (1.0 - r.w) * la);
            }
            // The water's surface: a light edge.
            if (tw > 0.0 && tw < tEnd) {
                // It thins out where it meets the glass, so the far edge is not a stair.
                float sh = (wet ? 0.20 : 0.42) * ease(0.0, 0.16, tEnd - tw);
                r = float4(mix(r.xyz, mix(tone1, white, 0.80), sh), r.w + (1.0 - r.w) * sh * 0.8);
            }
            float line = ease(0.030, 0.006, abs(lv));
            r = float4(mix(r.xyz, white, line * 0.85), r.w + (1.0 - r.w) * line * 0.85);
            return r;
        }

        float distanceTo(float3 p) {
            float3 q = toBody(p);
            float r = length(q);
            // A round bowl: a sphere with its top cut off and a thick lip.
            float d6 = r - 1.0 - softness(q / max(r, 0.0001)) * 0.45;
            float ct = max(d6, q.y - 0.80);
            float2 to = float2(length(q.xz) - 0.61, q.y - 0.80);
            return min(ct, length(to) - 0.060) * 0.95;
        }

        // Straight colour and opacity at `p`.
        float4 shade(float3 p, float3 n, float3 rd) {
            float dark = u.options.x;
            float3 tone0 = u.tone0.xyz;
            float3 tone1 = u.tone1.xyz;
            float3 white = float3(1.0, 1.0, 1.0);
            GlassLook k0 = lookAt(p, n, rd);
            float e = k0.e;
            float3 q = k0.q;
            float3 dirq = k0.dir;
            float touch = k0.touch;
            float3 hotc = mix(tone1, white, 0.45);
            float3 c;
            // Thin glass, and through it the water, the sand, the weeds and the fish.
            float3 rr = refract(rd, n, 0.86);
            if (q.y > 0.775) { rr = rd; }
            float3 d6 = normalize(toBody(p + rr * 0.1) - q);
            float3 q6 = q;
            float bb = dot(q6, d6);
            float tE = -bb + sqrt(max(bb * bb - dot(q6, q6) + 0.985, 0.0));
            float4 tk = tank(q6, d6, tE);
            c = tk.xyz;
            float A = tk.w;
            float gwv = exp(-square((length(float2(dirq.x, dirq.y + 0.6)) - u.gold.x) * 5.0)) * u.gold.y * 0.6;
            c = mix(c, float3(1.0, 0.84, 0.40), gwv / max(gwv + A, 0.001));
            A = A + gwv * (1.0 - A);
            c = mix(c, hotc, touch * 0.25);
            // The wall: pearl, thicker towards the edge.
            float wall = mix(0.05, 0.08, dark) + mix(0.34, 0.26, dark) * ease(0.35, 0.92, e);
            float3 pearl = mix(mix(tone1, tone0, 0.35), white, mix(0.45, 0.25, dark));
            c = (pearl * wall + c * A * (1.0 - wall)) / max(wall + A * (1.0 - wall), 0.001);
            A = wall + A * (1.0 - wall);
            // The lip.
            float lip = ease(0.735, 0.765, q.y);
            c = mix(c, mix(mix(tone1, white, 0.70), white, unit(n.y)), lip * 0.55);
            A = max(A, lip * mix(0.45, 0.42, dark));
            alpha = A;
            return glaze(c, p, n, rd, k0);
        }

#include "CreatureGlassTail.h"
