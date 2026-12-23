//
//  CreatureWear.h
//  DesignKit
//
//  What a body of glass wears (9.19.0): a party hat, a crown, a beanie, a taqiya, headphones,
//  glasses, sunglasses, a sleep mask. Solid things of their own materials, drawn over the body and
//  its swarm in the body's own space: they turn, lean and squash with it, its near side hides what
//  is behind it, and they drop their shadow on it. Included by CreatureGlassTail.h, so each body
//  has it with its own shape.
//

struct WearUniforms {
    float4 what;        // which one; how much is there, 0 to 1; how bold its thin parts are; time
    float4 head;        // xyz: the middle of the head a hat is made for; w: its radius
    float4 ears;        // half of the head's width at the ears, their height, the crown's height over
                        // them; w: the size of the cups
    float4 eyes;        // the left and the right eye on the face's ball
    float4 face;        // the ball's height; its size; how far the body stands out of it in front
                        // and at the side
    float4 sway;        // tilt aside, tilt ahead, how far it is lifted, w: its size
    float4 bound;       // xyz: a ball round it in the world; w: its radius
};

#define WEAR_PARTY_HAT 0
#define WEAR_CROWN 1
#define WEAR_BEANIE 2
#define WEAR_TAQIYA 3
#define WEAR_HEADPHONES 4
#define WEAR_GLASSES 5
#define WEAR_SUNGLASSES 6
#define WEAR_SLEEP_MASK 7

struct WearPoint {
    float d;            // how far the thing is
    int part;           // which part of it is nearest
};

struct WearLook {
    float3 colour;
    float gloss;        // a sharp highlight
    float metal;        // it mirrors in its own colour
    float cloth;        // light round its edge, as wool has
};

struct GlassWear {
    constant GlassUniforms &u;
    constant WearUniforms &w;
    thread GlassBody &body;

    // MARK: Shapes

    float2 turned(float2 p, float a) {
        float c = cos(a);
        float s = sin(a);
        return float2(c * p.x - s * p.y, s * p.x + c * p.y);
    }

    float capsule(float2 p, float2 a, float2 b, float r) {
        float2 pa = p - a;
        float2 ba = b - a;
        float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
        return length(pa - ba * h) - r;
    }

    float capsule(float3 p, float3 a, float3 b, float r) {
        float3 pa = p - a;
        float3 ba = b - a;
        float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
        return length(pa - ba * h) - r;
    }

    float oval(float2 p, float2 r) {
        float a = length(p / r);
        return a * (a - 1.0) / max(length(p / (r * r)), 0.001);
    }

    float oval(float3 p, float3 r) {
        float a = length(p / r);
        return a * (a - 1.0) / max(length(p / (r * r)), 0.001);
    }

    float box(float2 p, float2 b, float r) {
        float2 q = abs(p) - b + float2(r, r);
        return length(max(q, float2(0.0, 0.0))) + min(max(q.x, q.y), 0.0) - r;
    }

    float join(float a, float b, float k) {
        float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
        return mix(b, a, h) - k * h * (1.0 - h);
    }

    // A ball of yarn: tufts all over it.
    float pompom(float3 p, float r) {
        float l = length(p);
        if (l > r * 1.6) { return l - r * 1.12; }
        float3 n = p / max(l, 0.0001);
        float tufts = sin(n.x * 11.0 + 0.7) * sin(n.y * 11.0) * sin(n.z * 11.0 + 1.9);
        return (l - r * (1.0 + 0.10 * tufts)) * 0.8;
    }

    WearPoint nearer(WearPoint a, float d, int part) {
        if (d < a.d) {
            a.d = d;
            a.part = part;
        }
        return a;
    }

    // MARK: Hats, for a head of radius 1 round the origin

    float3 toHead(float3 q) {
        float3 p = (q - w.head.xyz) / w.head.w;
        p.y -= w.sway.z;
        // It gives less than the body does, and tilts about the crown of the head.
        p.y = (p.y - 0.88) * sqrt(1.0 + u.shape.x);
        p.xy = turned(p.xy, w.sway.x);
        p.yz = turned(p.yz, -w.sway.y);
        p /= w.sway.w;
        p.y += 0.88;
        return p;
    }

    // The cone's own axis: askew, a little to the side.
    float3 toCone(float3 p) {
        p.y -= 0.89;
        p.xy = turned(p.xy, -0.22);
        p.x += 0.03;
        return p;
    }

    WearPoint partyHat(float3 p) {
        WearPoint k = {1000.0, 0};
        p = toCone(p);
        float r = length(p.xz);
        float a = atan2(p.z, p.x);
        // A paper cone, open below.
        float2 e = float2(0.41, 0.0);
        float2 tip = float2(0.020, 0.55);
        float cone = capsule(float2(r, p.y), e, tip, 0.016);
        k = nearer(k, cone, 0);
        // A frill round its brim.
        float frill = capsule(float2(r, p.y - 0.012 * sin(a * 15.0)), float2(0.42, 0.005), float2(0.485, -0.030), 0.024);
        k = nearer(k, frill * 0.8, 1);
        k = nearer(k, pompom(p - float3(0.0, 0.575, 0.0), 0.095), 2);
        return k;
    }

    // How high the crown's edge is at an angle: five points, one in front.
    float crownEdge(float a) {
        float f = abs(fract((a - 1.5708) * 5.0 / 6.2832) - 0.5) * 2.0;
        return 0.16 + 0.27 * f * f * (0.45 + 0.55 * f);
    }

    WearPoint crown(float3 p) {
        WearPoint k = {1000.0, 0};
        p.y -= 0.835;
        float r = length(p.xz);
        float a = atan2(p.z, p.x);
        float wall = 0.50 + 0.10 * p.y;
        float side = abs(r - wall) - 0.018;
        float sheet = max(side, p.y - crownEdge(a));
        sheet = max(sheet, -p.y);
        k = nearer(k, sheet * 0.62 - 0.012, 0);
        // The two rolled edges of its band.
        k = nearer(k, length(float2(r - 0.505, p.y - 0.020)) - 0.036, 0);
        k = nearer(k, length(float2(r - 0.515, p.y - 0.150)) - 0.024, 0);
        // A ball on each point, a stone on the band under it.
        float s = 6.2832 / 5.0;
        float b = a - 1.5708;
        b -= s * floor(b / s + 0.5);
        float3 l = float3(r * sin(b), p.y, r * cos(b));
        k = nearer(k, length(l - float3(0.0, 0.455, 0.547)) - 0.052, 0);
        k = nearer(k, oval(l - float3(0.0, 0.085, 0.525), float3(0.080, 0.054, 0.045)), 1);
        // Small ones between.
        float h = a - 1.5708 + s * 0.5;
        h -= s * floor(h / s + 0.5);
        float3 m = float3(r * sin(h), p.y, r * cos(h));
        k = nearer(k, length(m - float3(0.0, 0.085, 0.520)) - 0.036, 2);
        return k;
    }

    WearPoint beanie(float3 p) {
        WearPoint k = {1000.0, 0};
        // Pulled down at the back.
        p.yz = turned(p.yz - float2(0.40, 0.0), 0.20) + float2(0.40, 0.0);
        float r = length(p.xz);
        float a = atan2(p.z, p.x);
        float rib = abs(sin(a * 17.0));
        float2 c = float2(r, p.y - 0.50);
        float dome = oval(c, float2(0.90, 0.74));
        // Hollow, so the glass shows no wool inside it.
        dome = max(dome - 0.010 * rib * body.ease(0.05, 0.45, r), 0.50 - p.y);
        k = nearer(k, dome * 0.85, 0);
        float cuff = capsule(float2(r, p.y), float2(0.875, 0.50), float2(0.835, 0.66), 0.088 + 0.014 * rib);
        k = nearer(k, cuff * 0.85, 1);
        k = nearer(k, pompom(p - float3(0.0, 1.31, 0.0), 0.175), 2);
        return k;
    }

    WearPoint taqiya(float3 p) {
        WearPoint k = {1000.0, 0};
        p.yz = turned(p.yz - float2(0.80, 0.0), 0.10) + float2(0.80, 0.0);
        float r = length(p.xz);
        // A low cap: a straight wall, a shallow crown, both softly rounded.
        float2 c = float2(r, p.y);
        float wall = 0.690 - 0.20 * (p.y - 0.75);
        float cap = max(r - wall, 0.745 - p.y);
        float top = oval(c - float2(0.0, 0.86), float2(0.78, 0.36));
        float d = -join(-cap, -top, 0.10);
        k = nearer(k, d * 0.9, 0);
        // Its edge and the seam round the crown, in cord.
        k = nearer(k, length(float2(r - 0.695, p.y - 0.755)) - 0.032, 1);
        k = nearer(k, length(float2(r - 0.590, p.y - 1.075)) - 0.018, 1);
        k = nearer(k, length(p - float3(0.0, 1.225, 0.0)) - 0.036, 1);
        return k;
    }

    // MARK: Headphones, round the widest part of the body

    WearPoint headphones(float3 q) {
        WearPoint k = {1000.0, 0};
        float3 p = q - float3(w.head.x, w.ears.y + w.sway.z, w.head.z);
        p.yz = turned(p.yz, -w.sway.y);
        p.xy = turned(p.xy, w.sway.x);
        float z = p.z;
        float2 arch = float2(w.ears.x + 0.075, w.ears.z + 0.075);
        // The band: a flat arch, thicker on top, with a pad under it.
        float ring = oval(p.xy, arch);
        float under = -p.y - 0.02;
        float wide = 0.080 + 0.045 * body.ease(0.2, 1.0, p.y / arch.y);
        float band = length(max(float2(abs(ring) - 0.012, abs(z) - wide + 0.02), float2(0.0, 0.0))) - 0.022;
        k = nearer(k, max(band, under), 0);
        float pad = length(max(float2(abs(ring + 0.045) - 0.004, abs(z) - wide), float2(0.0, 0.0))) - 0.028;
        k = nearer(k, max(pad, 0.62 * arch.y - p.y), 1);
        // A cup on each side: a cushion on the glass, a shell, a ring of light in it.
        float s = w.ears.w;
        float3 c = float3(abs(p.x) - w.ears.x, p.y, z) / s;
        c.xy = turned(c.xy, -0.10);
        float r = length(c.yz * float2(0.88, 1.0));
        float cushion = length(max(float2(r - 0.215, abs(c.x - 0.015) - 0.025), float2(0.0, 0.0))) - 0.058;
        k = nearer(k, cushion * s * 0.9, 1);
        float shell = length(max(float2(r - 0.175, abs(c.x - 0.125) - 0.025), float2(0.0, 0.0))) - 0.050;
        k = nearer(k, shell * s * 0.9, 0);
        k = nearer(k, (length(float2(r - 0.120, c.x - 0.198)) - 0.018) * s * 0.9, 2);
        return k;
    }

    // MARK: On the eyes

    // The frame of the face: x to the right, y up, z out, on a ball of radius 1; `half` is span
    // of what is between the eyes.
    float3 toFace(float3 q, thread float &span) {
        float3 p = (q - float3(0.0, w.face.x, 0.0)) / w.face.y;
        float2 at = (w.eyes.xy + w.eyes.zw) * 0.5;
        span = (w.eyes.z - w.eyes.x) * 0.5;
        float3 out = float3(at.x, at.y, sqrt(max(1.0 - dot(at, at), 0.05)));
        float3 across = normalize(cross(float3(0.0, 1.0, 0.0), out));
        float3 up = cross(out, across);
        float3 l = float3(dot(p, across), dot(p, up), dot(p, out));
        l.y -= w.sway.z;
        l.z -= w.sway.z * 0.5;
        return l;
    }

    // The arms of the glasses: round the body to its sides, at the eyes' height.
    float arms(float3 l, float from, float thin) {
        float2 around = float2(w.face.w + 0.022, w.face.z + 0.022);
        float a = atan2(abs(l.x) / around.x, l.z / around.y);
        float rise = 0.035;
        if (a > from && a < 1.62) {
            float ring = oval(float2(abs(l.x), l.z), around);
            return length(float2(ring, l.y - rise)) - thin;
        }
        float end = a <= from ? from : 1.62;
        float3 e = float3(sin(end) * around.x, rise, cos(end) * around.y);
        return length(float3(abs(l.x), l.y, l.z) - e) - thin;
    }

    // One lens's own plane: x and y in it, z through it.
    float3 toLens(float3 l, float span, float wrap) {
        float3 c = float3(abs(l.x) - span * 1.07, l.y, l.z - w.face.z - 0.030);
        c.xz = turned(c.xz, wrap);
        // Frames keep their shape while the body squashes.
        return float3(c.x * rsqrt(1.0 + u.shape.x), c.y * (1.0 + u.shape.x), c.z);
    }

    WearPoint glasses(float3 q) {
        WearPoint k = {1000.0, 0};
        float span;
        float3 l = toFace(q, span);
        float thin = 0.021 * w.what.z;
        float R = span * 0.94;
        float3 c = toLens(l, span, 0.20);
        float r = length(c.xy);
        k = nearer(k, length(float2(r - R, c.z)) - thin, 0);
        // The bridge.
        float gap = span * 1.07 - R * sqrt(1.0 + u.shape.x);
        float bow = 0.035 * (1.0 - body.unit(l.x * l.x / (gap * gap)));
        float3 b = float3(max(abs(l.x) - gap, 0.0), l.y - 0.030 - bow, l.z - w.face.z - 0.060);
        k = nearer(k, length(b) - thin * 0.9, 0);
        float from = asin(min((span * 1.05 + R) / (w.face.w + 0.022), 0.98));
        k = nearer(k, arms(l, from, thin * 0.8), 0);
        k = nearer(k, max(r - R, abs(c.z) - 0.004), 1);
        return k;
    }

    WearPoint sunglasses(float3 q) {
        WearPoint k = {1000.0, 0};
        float span;
        float3 l = toFace(q, span);
        float3 c = toLens(l, span, 0.24);
        // Wide above, narrower below.
        float2 s = float2(span * 0.98, span * 0.80);
        float2 f = c.xy - float2(0.012, -0.02);
        f.x /= 1.0 + 0.16 * f.y / s.y;
        float flat = box(f, s, span * 0.40);
        float lens = max(flat + 0.03, abs(c.z) - 0.014);
        k = nearer(k, lens * 0.9, 1);
        float rim = length(float2(max(abs(flat + 0.010) - 0.010, 0.0), max(abs(c.z) - 0.018, 0.0))) - 0.018 * w.what.z;
        k = nearer(k, rim * 0.9, 0);
        float gap = span * 0.16;
        float3 b = float3(max(abs(l.x) - gap, 0.0), l.y - 0.055, l.z - w.face.z - 0.058);
        k = nearer(k, length(b * float3(1.0, 0.72, 1.0)) - 0.034, 0);
        float from = asin(min(span * 1.98 / (w.face.w + 0.022), 0.98));
        float arm = arms(float3(l.x, (l.y - 0.035) * 0.62 + 0.035, l.z), from, 0.026);
        k = nearer(k, arm, 0);
        return k;
    }

    // The mask's outline, flat: under 0 inside.
    float maskShape(float2 a, float span) {
        float2 m = float2(abs(a.x), a.y);
        float eye = oval(m - float2(span * 0.98, 0.0), float2(span * 1.16, span * 0.98));
        float mid = box(a - float2(0.0, span * 0.16), float2(span * 0.9, span * 0.58), span * 0.3);
        return join(eye, mid, span * 0.34);
    }

    WearPoint sleepMask(float3 q) {
        WearPoint k = {1000.0, 0};
        float span;
        float3 l = toFace(q, span);
        // It lies on the body: flattened out along it.
        float3 p = l / float3(w.face.w, 1.0, w.face.z);
        float r = length(p);
        float2 a = float2(atan2(p.x, p.z), asin(clamp(p.y / max(r, 0.0001), -1.0, 1.0)));
        float flat = maskShape(a, span);
        float puff = 0.030 * body.unit(-flat * 7.0);
        float sheet = max(abs(r - 1.018) - 0.018 - puff, flat);
        k = nearer(k, sheet * 0.75 - 0.012, 0);
        // Its piping, and the band round the head.
        k = nearer(k, (length(float2(flat, r - 1.030)) - 0.022) * 0.75, 1);
        float strap = length(max(float2(abs(a.y) - 0.045, abs(r - 1.020) - 0.004), float2(0.0, 0.0))) - 0.012;
        k = nearer(k, strap * 0.75, 1);
        return k;
    }

    // MARK: All of it

    WearPoint at(float3 q) {
        int what = int(w.what.x + 0.5);
        if (what == WEAR_GLASSES) { return glasses(q); }
        if (what == WEAR_SUNGLASSES) { return sunglasses(q); }
        if (what == WEAR_SLEEP_MASK) { return sleepMask(q); }
        if (what == WEAR_HEADPHONES) { return headphones(q); }
        float3 p = toHead(q);
        WearPoint k;
        if (what == WEAR_PARTY_HAT) {
            k = partyHat(p);
        } else if (what == WEAR_CROWN) {
            k = crown(p);
        } else if (what == WEAR_BEANIE) {
            k = beanie(p);
        } else {
            k = taqiya(p);
        }
        k.d *= w.head.w * w.sway.w;
        return k;
    }

    // In the world: a squashed body's space is squashed too.
    float distanceTo(float3 p) { return at(body.toBody(p)).d * 0.88; }

    float3 normalAt(float3 p) {
        float e = 0.004;
        float3 a = float3(1.0, -1.0, -1.0);
        float3 b = float3(-1.0, -1.0, 1.0);
        float3 c = float3(-1.0, 1.0, -1.0);
        float3 d = float3(1.0, 1.0, 1.0);
        return normalize(a * distanceTo(p + a * e) + b * distanceTo(p + b * e)
            + c * distanceTo(p + c * e) + d * distanceTo(p + d * e));
    }

    // MARK: Materials

    // A ram's horn of the Kazakh ornament and its mirror, in a cell from -1 to 1: under 0 inside.
    float horn(float2 p) {
        p.x = abs(p.x);
        float2 c = p - float2(0.44, 0.18);
        float r = length(c);
        float a = atan2(c.y, c.x);
        // The curl: a ring open towards the stem, ending in a dot.
        float curl = abs(r - 0.32) - 0.095;
        if (a < -0.55 && a > -1.75) { curl = 0.2; }
        float stem = capsule(p, float2(0.0, -0.85), float2(0.16, 0.05), 0.095);
        float eye = r - 0.10;
        return min(min(curl, stem), eye);
    }

    WearLook lookOf(float3 q, int part) {
        WearLook k = {float3(1.0, 1.0, 1.0), 0.4, 0.0, 0.0};
        int what = int(w.what.x + 0.5);
        float3 cream = float3(1.0, 0.95, 0.86);
        float3 gold = float3(1.0, 0.73, 0.24);
        if (what == WEAR_PARTY_HAT) {
            float3 p = toCone(toHead(q));
            if (part == 0) {
                // Stripes that run round and up.
                float a = atan2(p.z, p.x) / 6.2832;
                float s = abs(fract(p.y * 3.6 + a) - 0.5) * 2.0;
                k.colour = mix(float3(0.98, 0.27, 0.47), float3(1.0, 0.80, 0.30), body.ease(0.46, 0.54, s));
                k.gloss = 0.45;
            } else {
                k.colour = part == 1 ? float3(1.0, 0.90, 0.55) : float3(1.0, 0.86, 0.42);
                k.gloss = 0.05;
                k.cloth = 1.0;
            }
        } else if (what == WEAR_CROWN) {
            k.colour = gold;
            k.gloss = 1.0;
            k.metal = 1.0;
            if (part > 0) {
                k.colour = part == 1 ? float3(0.90, 0.07, 0.28) : float3(0.16, 0.50, 0.98);
                k.metal = 0.0;
            }
        } else if (what == WEAR_BEANIE) {
            float3 p = toHead(q);
            float a = atan2(p.z, p.x);
            float rib = abs(sin(a * 17.0));
            k.colour = part == 0 ? float3(0.93, 0.27, 0.25) : cream;
            if (part != 2) { k.colour *= 0.80 + 0.20 * rib; }
            k.gloss = 0.02;
            k.cloth = 1.0;
        } else if (what == WEAR_TAQIYA) {
            float3 p = toHead(q);
            p.yz = turned(p.yz - float2(0.80, 0.0), 0.10) + float2(0.80, 0.0);
            float r = length(p.xz);
            float a = atan2(p.z, p.x);
            k.colour = float3(0.56, 0.06, 0.20);
            k.gloss = 0.12;
            k.cloth = 0.7;
            float inlay = 1.0;
            if (part == 0 && p.y < 1.07 && p.y > 0.76) {
                // Horns round the wall, one pair in front.
                float n = 9.0;
                float f = fract((a - 1.5708) * n / 6.2832 + 0.5) * 2.0 - 1.0;
                inlay = horn(float2(f * 1.12, (p.y - 0.925) / 0.150));
            } else if (part == 0 && r < 0.55) {
                float n = 8.0;
                float f = fract((a - 1.5708) * n / 6.2832 + 0.5) - 0.5;
                inlay = oval(float2(f * r * 6.2832 / n, r - 0.33), float2(0.050, 0.13)) / 0.1;
            }
            float cord = max(body.ease(0.05, -0.03, inlay), part == 1 ? 1.0 : 0.0);
            k.colour = mix(k.colour, gold, cord);
            k.gloss = mix(k.gloss, 0.7, cord);
            k.metal = cord * 0.7;
        } else if (what == WEAR_HEADPHONES) {
            if (part == 0) {
                k.colour = float3(0.97, 0.96, 0.99);
                k.gloss = 0.9;
            } else if (part == 1) {
                k.colour = float3(0.23, 0.20, 0.34);
                k.gloss = 0.10;
                k.cloth = 0.4;
            } else {
                k.colour = u.tone1.xyz;
                k.gloss = 0.4;
            }
        } else if (what == WEAR_GLASSES) {
            k.colour = mix(gold, float3(0.80, 0.42, 0.20), 0.25);
            k.gloss = 1.0;
            k.metal = 0.9;
        } else if (what == WEAR_SUNGLASSES) {
            k.colour = float3(0.085, 0.075, 0.125);
            k.gloss = 1.0;
            if (part == 1) {
                float span;
                float3 l = toFace(q, span);
                k.colour = mix(float3(0.52, 0.20, 0.50), float3(0.06, 0.05, 0.14), body.ease(-0.75, 0.45, l.y / span));
                float s = abs(l.x) - span - l.y * 0.5 * (l.x > 0.0 ? 1.0 : -1.0);
                float streak = body.ease(0.060, 0.035, abs(s + span * 0.40)) + body.ease(0.026, 0.012, abs(s + span * 0.10));
                k.colour = mix(k.colour, float3(1.0, 1.0, 1.0), streak * 0.55 * body.ease(-0.50, 0.55, l.y / span));
            }
        } else {
            float span;
            float3 l = toFace(q, span);
            float3 p = l / float3(w.face.w, 1.0, w.face.z);
            float2 a = float2(atan2(p.x, p.z), asin(clamp(p.y / max(length(p), 0.0001), -1.0, 1.0)));
            k.colour = part == 0 ? float3(0.40, 0.33, 0.78) : float3(0.80, 0.74, 1.0);
            k.gloss = 0.22;
            k.cloth = 0.5;
            if (part == 0) {
                // Closed eyes with lashes, sewn on it.
                float2 e = float2(abs(a.x) - span * 0.94, a.y + span * 0.02);
                float line = span * 0.075;
                float R = span * 0.50;
                float lid = abs(length(e - float2(0.0, R * 0.55)) - R) - line;
                lid = max(lid, e.y - R * 0.12);
                float sewn = lid;
                for (int i = -1; i < 2; i++) {
                    float t = float(i) * 0.62;
                    float2 way = float2(sin(t), -cos(t));
                    float2 c = float2(0.0, R * 0.55);
                    sewn = min(sewn, capsule(e, c + way * R, c + way * (R * 1.42), line * 0.8));
                }
                k.colour = mix(k.colour, float3(0.96, 0.92, 1.0), body.ease(line * 0.35, -line * 0.35, sewn));
            }
        }
        return k;
    }

    // The colour of the thing at `p`: the same sun, sky and highlights as the body's.
    float3 shade(float3 p, float3 n, float3 rd, WearLook k) {
        float dark = u.options.x;
        float3 white = float3(1.0, 1.0, 1.0);
        float3 tone0 = u.tone0.xyz;
        float3 tone1 = u.tone1.xyz;
        float ndv = body.unit(dot(n, -rd));
        float sun = body.unit(dot(n, body.sun()) * 0.62 + 0.38);
        float sky = 0.5 + 0.5 * n.y;
        // Darker where it meets the body.
        float near = body.distanceTo(p + n * 0.06);
        float open = 0.62 + 0.38 * body.ease(-0.02, 0.07, near);
        float light = (0.40 + 0.22 * sky + 0.46 * sun) * open;
        float3 c = k.colour * light;
        // Shadows are never grey: the thing's own colour, deeper.
        c = mix(c, c * (0.55 + 0.45 * k.colour), 1.0 - sun);
        // The body's light from below.
        c += (tone0 * 0.5 + tone1 * 0.5) * (body.unit(0.25 - n.y * 0.75) * (0.10 + 0.12 * dark) * (1.0 - 0.5 * k.metal));
        float3 r = reflect(rd, n);
        float window = body.softbox(r, body.sun(), 0.30, 0.20, 0.10);
        float strip = body.softbox(r, normalize(float3(0.72, 0.25, 0.55)), 0.06, 0.45, 0.08);
        float3 shine = mix(white, min(k.colour * 1.25 + white * 0.25, white), k.metal);
        // Metal has a sky and a ground in it.
        float band = body.ease(-0.15, 0.25, r.y) * 0.55 + body.ease(0.35, 0.85, r.y) * 0.45;
        c = mix(c, k.colour * (0.42 + 0.78 * band) * open + k.colour * k.colour * 0.10, k.metal * 0.75);
        c = mix(c, shine, min(window * 0.85 + strip * 0.30, 0.92) * k.gloss);
        // A soft edge of light: wool's, and the air's.
        float edge = pow(1.0 - ndv, 3.0);
        c = mix(c, min(k.colour * 1.15 + white * 0.22, white), edge * k.cloth * 0.55);
        c += mix(tone1, white, 0.35) * (edge * mix(0.06, 0.26, dark));
        return min(c, white);
    }

    // MARK: A pixel, premultiplied, over the body's

    float4 pixel(float2 at) {
        float2 uv = (at - float2(u.view.x, u.view.y) * 0.5) * (2.0 / u.view.y);
        float fov = u.view.w;
        float3 ro = u.camera.xyz;
        float3 rd = normalize(u.cameraX.xyz * (uv.x * fov) + u.cameraY.xyz * (uv.y * fov) - u.cameraZ.xyz);
        float px = 2.0 * fov / u.view.y * length(ro) * 0.95;
        float4 none = float4(0.0, 0.0, 0.0, 0.0);
        float dark = u.options.x;

        float3 oc = ro - w.bound.xyz;
        float b = dot(oc, rd);
        float q = b * b - dot(oc, oc) + w.bound.w * w.bound.w;
        if (q <= 0.0) { return none; }
        q = sqrt(q);
        float start = -b - q;
        float end = -b + q;

        // The thing.
        float t = start;
        float hit = 1000.0;
        float near = 10.0;
        float nearAt = start;
        for (int i = 0; i < 56; i++) {
            float d = distanceTo(ro + rd * t);
            if (d < near) {
                near = d;
                nearAt = t;
            }
            if (d < 0.0015) {
                hit = t;
                break;
            }
            t += d;
            if (t > end) { break; }
        }
        float cover = 1.0;
        if (hit > 999.0) {
            cover = body.ease(px * 1.2, 0.0, near);
            if (cover > 0.0) { hit = nearAt; }
        }

        // The body, near it.
        float wall = 1000.0;
        t = start;
        for (int i = 0; i < 40; i++) {
            float d = body.distanceTo(ro + rd * t);
            if (d < 0.003) {
                wall = t;
                break;
            }
            t += d * 0.9;
            if (t > end) { break; }
        }

        float4 col = none;
        if (wall < 999.0 && wall < hit) {
            // Its shadow on the body: close under it, and away from the sun.
            float3 p = ro + rd * wall;
            float d = max(distanceTo(p), 0.0);
            float s = max(distanceTo(p + body.sun() * 0.16), 0.0);
            float a = 0.42 * exp(-d * 16.0) + 0.24 * exp(-s * 12.0);
            a = min(a, 0.5) * mix(0.80, 1.0, dark) * w.what.y;
            a *= body.ease(1.0, 0.85, length(p - w.bound.xyz) / w.bound.w);
#if BODY == 3
            // A flame lights its own shadows.
            a *= 0.45;
#endif
            col = float4(u.tone0.xyz * (0.22 * (1.0 - 0.6 * dark) * a), a);
        }
        if (hit < 999.0 && cover > 0.0) {
            float3 p = ro + rd * hit;
            float3 n = normalAt(p);
            float3 bp = body.toBody(p);
            int part = at_part(bp);
            WearLook k = lookOf(bp, part);
            float3 c = shade(p, n, rd, k);
            float a = cover;
            int what = int(w.what.x + 0.5);
            if (what == WEAR_GLASSES && part == 1) {
                // A clear lens: a little light in it, a glint across.
                float span;
                float3 l = toFace(bp, span);
                float streak = body.ease(0.075, 0.045, abs(l.x - l.y * 0.55 + span * 1.20))
                    + body.ease(0.075, 0.045, abs(l.x - l.y * 0.55 - span * 0.94));
                a *= 0.14 + 0.34 * streak;
                c = float3(1.0, 1.0, 1.0);
            }
            if (wall < hit - 0.02) {
                // Behind the wall: seen through clear glass, hidden by jelly and fire.
#if BODY == 0 || BODY == 1
                // A hat's far edge only just shows, or it would read as a shadow on the brow.
                a *= what < WEAR_HEADPHONES ? 0.14 : (what == WEAR_HEADPHONES ? 0.24 : 0.42);
                c = mix(c, u.tone1.xyz, 0.30);
#else
                a = 0.0;
#endif
            }
            a *= w.what.y;
            // Increase Contrast: a clear edge.
            c = mix(c, mix(c * 0.35, float3(1.0, 1.0, 1.0), dark), u.cameraX.w * body.ease(0.55, 0.80, 1.0 - body.unit(-dot(n, rd))) * 0.8);
            col = body.over(col, c, a);
        }
        return col;
    }

    int at_part(float3 q) { return at(q).part; }
};
