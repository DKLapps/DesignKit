//
//  DropShader.swift
//  DesignKit Gallery
//
//  The glass "Drop" probe: the Metal source its bodies share, the glass of the Drop, and the
//  particles inside. A skin's own part is in TankShader, SlimeShader or SparkShader. The source
//  is compiled on the device when the screen opens (`makeLibrary(source:)`): this is an
//  experiment of the Gallery's alone, so nothing of it goes into the .metallib the apps get. A
//  body that becomes a component moves to Shaders/ and is compiled by CI like the others.
//

enum DropShader {
    /// The whole source for one body. `DropUniforms` and `DropParticle` here match the Swift
    /// structs in DropRenderer.swift.
    static func source(for skin: DropSkin) -> String {
        let body: String
        switch skin {
        case .drop: body = glass
        case .tank: body = TankShader.body
        case .slime: body = SlimeShader.body
        case .spark: body = SparkShader.body
        }
        return "#define BODY \(skin.shaderNumber)\n" + head + body + tail
    }

    private static let head = #"""
    #include <metal_stdlib>
    using namespace metal;

    struct DropUniforms {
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

    struct DropLook {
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

    struct DropBody {
        constant DropUniforms &u;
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
        DropLook lookAt(float3 p, float3 n, float3 rd) {
            DropLook k;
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
        float4 glaze(float3 c, float3 p, float3 n, float3 rd, DropLook k) {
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


    """#

    // MARK: The Drop

    private static let glass = #"""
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
            DropLook k0 = lookAt(p, n, rd);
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

    """#

    // MARK: The picture

    private static let tail = #"""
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
                float4 b = shade(p, normalAt(p), rd);
                if (near > 0.0012) { b.w *= ease(px * 1.2, 0.0, near); }
                col = over(col, min(b.xyz, white), b.w);
            }

            if (coin.x < hit) { col = float4(coinShade(coin.yzw, rd), 1.0); }
            return col;
        }
    };

    struct DropCorner {
        float4 position [[position]];
    };

    // One triangle over the whole picture.
    vertex DropCorner dropVertex(uint id [[vertex_id]]) {
        DropCorner out;
        out.position = float4(id == 1 ? 3.0 : -1.0, id == 2 ? 3.0 : -1.0, 0.0, 1.0);
        return out;
    }

    fragment float4 dropFragment(DropCorner in [[stage_in]],
                                 constant DropUniforms &u [[buffer(0)]]) {
        DropBody body{u, 1.0};
        return body.pixel(float2(in.position.x, u.view.y - in.position.y));
    }

    struct DropParticle {
        float4 place;       // xyz: in the world; w: radius
        float4 colour;      // rgb; w: opacity
        float4 stretch;     // xy: which way it is drawn out, and by how much
    };

    struct DropSpark {
        float4 position [[position]];
        float size [[point_size]];
        float4 colour;
        float4 stretch;     // xy: the direction; z: the amount; w: dark
    };

    vertex DropSpark sparkVertex(uint id [[vertex_id]],
                                 device const DropParticle *particles [[buffer(0)]],
                                 constant DropUniforms &u [[buffer(1)]]) {
        DropParticle p = particles[id];
        float3 d = p.place.xyz - u.camera.xyz;
        float z = -dot(d, u.cameraZ.xyz);
        float fov = u.view.w;
        float k = length(p.stretch.xy);
        DropSpark out;
        out.position = float4(dot(d, u.cameraX.xyz) / (z * fov) * u.view.y / u.view.x,
                              dot(d, u.cameraY.xyz) / (z * fov), 0.0, 1.0);
        out.size = 4.4 * (1.0 + k) * p.place.w / (z * fov) * u.view.y * 0.5;
        float dark = u.options.x;
        float3 white = float3(1.0, 1.0, 1.0);
        out.colour = float4(mix(p.colour.xyz * 0.55 + white * 0.45, p.colour.xyz * 0.8 + white * 0.2, dark),
                            p.colour.w);
        float2 way = float2(1.0, 0.0);
        if (k > 0.001) { way = p.stretch.xy / k; }
        out.stretch = float4(way.x, way.y, k, dark);
        return out;
    }

    // A soft disc, drawn out along its way through the glass.
    fragment float4 sparkFragment(DropSpark in [[stage_in]], float2 at [[point_coord]]) {
        float2 q = float2((at.x - 0.5) * 4.4, (0.5 - at.y) * 4.4);
        float2 way = in.stretch.xy;
        float l = length(float2(dot(q, way), (q.x * way.y - q.y * way.x) * (1.0 + in.stretch.z)));
        float a = 1.0 - smoothstep(0.7, 1.0, l)
            + 0.22 * exp(-l * l * 1.1) * mix(0.4, 1.0, in.stretch.w) * (1.0 - smoothstep(1.6, 2.2, l));
        a = min(1.0, a * in.colour.w);
        return float4(in.colour.xyz * a, a);
    }
    """#
}
