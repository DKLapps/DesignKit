//
//  CreatureWear.h
//  DesignKit
//
//  What a body of glass wears (9.21.0): a party hat, a crown, a beanie, a taqiya, headphones,
//  glasses, sunglasses, a sleep mask; since 9.22.0 a top hat, a scholar's cap, star glasses, a
//  scarf, a bow tie, a cape, a piggy bank beside it. Solid things of their own materials, drawn over the body and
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
    float4 sway;        // tilt aside, tilt ahead, how far it is lifted; w: how askew the cone sits
    float4 bound;       // xyz: a ball round it in the world; w: its radius
    float4 neck;        // under the mouth: the height, half of the width, half of the depth; w: how
                        // far what hangs from it stands out
    float4 stand;       // what stands beside: x, z in the world, its size; w: which way it looks
    // How a companion lives (CreatureCompanion.swift); all 0: it stands still.
    float4 pet;         // squash, how high it hops, its roll; w: a coin's turn
    float4 petHead;     // the head's turn, its nod, its tilt; w: the ears, -1 hanging to 1 pricked up
    float4 petFace;     // how far the eyes are shut, 0 to 1; how glad they are, 0 to 1; the mouth
                        // open, 0 to 1; w: the snout's sniff
    float4 petParts;    // the tail's wag; the trot's phase and its height; w: how far the coin is over
                        // its place in the slot
};

#define WEAR_PARTY_HAT 0
#define WEAR_CROWN 1
#define WEAR_BEANIE 2
#define WEAR_TAQIYA 3
#define WEAR_HEADPHONES 4
#define WEAR_GLASSES 5
#define WEAR_SUNGLASSES 6
#define WEAR_SLEEP_MASK 7
#define WEAR_TOP_HAT 8
#define WEAR_SCHOLAR_CAP 9
#define WEAR_STAR_GLASSES 10
#define WEAR_SCARF 11
#define WEAR_BOW_TIE 12
#define WEAR_CAPE 13
#define WEAR_PIGGY 14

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
        // It gives less than the body does, and slides on the head as it tilts, so its edge stays
        // on it all round.
        p.y = (p.y - 0.88) * sqrt(1.0 + u.shape.x) + 0.88;
        p.xy = turned(p.xy, w.sway.x);
        p.yz = turned(p.yz, -w.sway.y);
        return p;
    }

    // The cone's own axis: askew, a little to the side.
    float3 toCone(float3 p) {
        p.xy = turned(p.xy, -w.sway.w);
        p.y -= 0.89;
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
        p.yz = turned(p.yz, 0.17);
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
        p.yz = turned(p.yz, 0.10);
        float r = length(p.xz);
        // A low cap: a wall that leans in, a round crown, one soft edge between them.
        float2 c = float2(r, p.y);
        float wall = 0.690 - 0.24 * (p.y - 0.74);
        float cap = max(r - wall, 0.735 - p.y);
        float top = oval(c - float2(0.0, 0.74), float2(0.80, 0.46));
        float d = -join(-cap, -top, 0.16);
        k = nearer(k, d * 0.9, 0);
        // Its edge in cord, and a button on the crown.
        k = nearer(k, length(float2(r - 0.690, p.y - 0.745)) - 0.021, 1);
        k = nearer(k, length(p - float3(0.0, 1.195, 0.0)) - 0.034, 1);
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
        // The pad's ends are round.
        float past = max(0.70 * arch.y - p.y, 0.0);
        float pad = length(float3(max(abs(ring + 0.045) - 0.004, 0.0), max(abs(z) - wide, 0.0), past)) - 0.028;
        k = nearer(k, pad, 1);
        // A cup on each side: a cushion on the glass, a shell, a ring of light in it.
        float s = w.ears.w;
        // They keep their shape while the body squashes.
        float sx = rsqrt(1.0 + u.shape.x);
        float3 c = float3((abs(p.x) - w.ears.x) * sx, p.y * (1.0 + u.shape.x), z * sx) / s;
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

    // One lens's own plane: x and y in it, z through it; `aside` is how far it is from the nose.
    float3 toLens(float3 l, float aside, float wrap) {
        float3 c = float3(abs(l.x) - aside, l.y, l.z - w.face.z - 0.030);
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
        // Stretched thin, the body leaves the lenses less room: they do not run into each other.
        float across = R * sqrt(1.0 + u.shape.x);
        float aside = max(span * 1.07, across + thin * 1.3);
        float3 c = toLens(l, aside, 0.20);
        float r = length(c.xy);
        k = nearer(k, length(float2(r - R, c.z)) - thin, 0);
        // The bridge.
        float gap = max(aside - across, 0.012);
        float bow = 0.035 * (1.0 - body.unit(l.x * l.x / (gap * gap)));
        float3 b = float3(max(abs(l.x) - gap, 0.0), l.y - 0.030 - bow, l.z - w.face.z - 0.060);
        k = nearer(k, length(b) - thin * 0.9, 0);
        float from = asin(min((aside + across - 0.01) / (w.face.w + 0.022), 0.98));
        k = nearer(k, arms(l, from, thin * 0.8), 0);
        k = nearer(k, max(r - R, abs(c.z) - 0.004), 1);
        return k;
    }

    WearPoint sunglasses(float3 q) {
        WearPoint k = {1000.0, 0};
        float span;
        float3 l = toFace(q, span);
        float across = span * 1.02 * sqrt(1.0 + u.shape.x);
        float aside = max(span * 1.09, across + 0.02);
        float3 c = toLens(l, aside, 0.24);
        // Wide above, narrower below.
        float2 s = float2(span * 0.98, span * 0.80);
        float2 f = c.xy - float2(0.012, -0.02);
        f.x /= 1.0 + 0.16 * f.y / s.y;
        float flat = box(f, s, span * 0.40);
        float lens = max(flat + 0.03, abs(c.z) - 0.014);
        k = nearer(k, lens * 0.9, 1);
        // One round profile, a little flat: no creases to sparkle.
        float rim = length(float2(flat + 0.012, c.z * 0.72)) - 0.027 * (0.6 + 0.4 * w.what.z);
        k = nearer(k, rim * 0.9, 0);
        float gap = span * 0.16;
        float3 b = float3(max(abs(l.x) - gap, 0.0), l.y - 0.055, l.z - w.face.z - 0.058);
        k = nearer(k, length(b * float3(1.0, 0.72, 1.0)) - 0.034, 0);
        float from = asin(min((aside + across * 0.92) / (w.face.w + 0.022), 0.98));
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
#if BODY == 3
        // The flame swells over the eyes: it lies further out there.
        r -= 0.045 * body.ease(1.5, 0.3, abs(a.x));
#endif
        float puff = 0.034 * body.ease(0.0, -span * 0.8, flat);
        float sheet = max(abs(r - 1.018) - 0.018 - puff, flat);
        k = nearer(k, sheet * 0.75 - 0.012, 0);
        // Its piping, and the band round the head.
        k = nearer(k, (length(float2(flat, r - 1.030)) - 0.024) * 0.75, 1);
        float strap = length(max(float2(abs(a.y) - 0.045, abs(r - 1.020) - 0.004), float2(0.0, 0.0))) - 0.012;
        k = nearer(k, strap * 0.75, 1);
        return k;
    }

    // MARK: More hats

    // A silk hat: a brim that curls up at the sides, a tall crown a little narrower in its middle.
    WearPoint topHat(float3 p) {
        WearPoint k = {1000.0, 0};
        p.xy = turned(p.xy, BODY == 1 ? 0.05 : 0.13);
        p.yz = turned(p.yz, 0.03);
        p.y -= BODY == 1 ? 0.835 : 0.875;
        float r = length(p.xz);
        float curl = 0.13 * body.ease(0.30, 0.70, abs(p.x)) - 0.03 * body.ease(0.3, 0.7, abs(p.z));
        float brim = length(max(float2(r - 0.640, abs(p.y - curl) - 0.004), float2(0.0, 0.0))) - 0.026;
        k = nearer(k, brim * 0.8, 0);
        float h = p.y - 0.33;
        float wall = 0.415 + 0.20 * h * h + 0.05 * h;
        float tube = length(max(float2(r - wall + 0.05, abs(h) - 0.30), float2(0.0, 0.0))) - 0.05;
        k = nearer(k, tube * 0.9, 0);
        float ribbon = max(abs(r - wall - 0.004) - 0.014, abs(p.y - 0.115) - 0.075);
        k = nearer(k, ribbon * 0.9 - 0.006, 1);
        return k;
    }

    // A scholar's cap: a round cap under a square board, a cord and a tassel over its edge.
    WearPoint scholarCap(float3 p) {
        WearPoint k = {1000.0, 0};
        p.y += 0.005;
        p.yz = turned(p.yz, -0.15);
        float r = length(p.xz);
        float wall = 0.670 - 0.10 * (p.y - 0.74);
        float cap = max(max(r - wall, 0.690 - p.y), p.y - 1.06);
        k = nearer(k, cap * 0.9 - 0.015, 0);
        k = nearer(k, length(float2(r - 0.684, p.y - 0.708)) - 0.022, 2);
        float3 b = p - float3(0.0, 1.095, 0.0);
        b.xz = turned(b.xz, 0.62);
        float3 e = abs(b) - float3(0.640, 0.012, 0.640);
        float board = length(max(e, float3(0.0, 0.0, 0.0))) + min(max(e.x, max(e.y, e.z)), 0.0) - 0.022;
        k = nearer(k, board, 1);
        k = nearer(k, oval(p - float3(0.0, 1.135, 0.0), float3(0.075, 0.035, 0.075)), 2);
        // Over the board to the right, and down.
        float3 edge = float3(0.560, 1.132, 0.500);
        float3 low = edge + float3(0.045, -0.30, 0.055);
        k = nearer(k, capsule(p, float3(0.0, 1.135, 0.0), edge, 0.018), 2);
        k = nearer(k, capsule(p, edge, low, 0.018), 2);
        k = nearer(k, length(p - low) - 0.048, 2);
        float3 t = p - low - float3(0.004, -0.13, 0.004);
        float tr = length(t.xz);
        float tuft = max(tr - 0.050 - 0.030 * (0.10 - t.y), abs(t.y) - 0.10) - 0.008 * abs(sin(atan2(t.z, t.x) * 6.0));
        k = nearer(k, tuft * 0.8, 2);
        return k;
    }

    // MARK: Stars on the eyes

    float star(float2 p, float R, float inner) {
        float a = atan2(p.x, p.y);
        float s = 6.2832 / 5.0;
        a = abs(a - s * floor(a / s + 0.5));
        float l = length(p);
        float2 q = float2(l * sin(a), l * cos(a));
        // The edge from a tip to the notch beside it.
        float2 tip = float2(0.0, R);
        float2 dent = float2(inner * sin(s * 0.5), inner * cos(s * 0.5));
        float2 e = dent - tip;
        float2 o = q - tip;
        float h = clamp(dot(o, e) / dot(e, e), 0.0, 1.0);
        float d = length(o - e * h);
        return (e.x * o.y - e.y * o.x) < 0.0 ? -d : d;
    }

    WearPoint starGlasses(float3 q) {
        WearPoint k = {1000.0, 0};
        float span;
        float3 l = toFace(q, span);
        float squash = sqrt(1.0 + u.shape.x);
        float aside = span * 1.17 * max(squash, 1.0);
        float3 c = toLens(l, aside, 0.22);
        c.y -= 0.040;
        // Round-cornered: the star of the lens, and its rim round it.
        float flat = star(c.xy, span * 1.12, span * 0.71) - span * 0.15;
        float lens = max(flat + 0.02, abs(c.z) - 0.006);
        k = nearer(k, lens * 0.9, 1);
        float rim = length(float2(flat + 0.006, c.z * 0.80)) - 0.033 * (0.65 + 0.35 * w.what.z);
        k = nearer(k, rim * 0.85, 0);
        float3 n = float3(max(abs(l.x) - span * 0.20, 0.0), l.y - 0.085 - 0.03 * body.unit(1.0 - abs(l.x) / (span * 0.4)), l.z - w.face.z - 0.055);
        k = nearer(k, length(n) - 0.022, 0);
        float from = asin(min((aside + span * 1.02) / (w.face.w + 0.022), 0.98));
        k = nearer(k, arms(float3(l.x, (l.y - 0.035) * 0.75 + 0.035, l.z), from, 0.024), 0);
        return k;
    }

    // MARK: Under the mouth

    // Round the body at the neck: x across the ring's band (out is over 0), y up, z along it.
    float ring(float3 q) { return oval(q.xz, w.neck.yz); }

    // The frame of what hangs from the ring at an angle: x aside, y up, z out.
    float3 hung(float3 q, float a) {
        float3 at = float3(sin(a) * w.neck.y, w.neck.x, cos(a) * w.neck.z);
        float3 l = q - at;
        l.xz = turned(l.xz, a);
        return l;
    }

    // A flat soft strip that hangs, from its top at the origin.
    float strip(float3 l, float lean, float2 size, float out) {
        l.xy = turned(l.xy, lean);
        l.z -= 0.055 + out * body.unit(-l.y / size.y) * size.y;
        l.y += size.y * 0.5;
        l.z += 0.018 * sin(l.y * 9.0);
        float3 e = abs(l) - float3(size.x, size.y * 0.5, 0.012);
        return length(max(e, float3(0.0, 0.0, 0.0))) + min(max(e.x, max(e.y, e.z)), 0.0) - 0.034;
    }

    WearPoint scarf(float3 q) {
        WearPoint k = {1000.0, 0};
        q.xz = q.xz / (1.0 + 0.45 * w.sway.z);
        float a = atan2(q.x, q.z);
        float s = ring(q);
        float knit = 0.007 * sin(a * 64.0);
        // Twice round, the upper turn a little askew over the lower.
        float y = q.y - w.neck.x;
        float low = length(max(abs(float2(s - 0.045, y + 0.045)) - float2(0.018, 0.050), float2(0.0, 0.0))) - 0.062 - knit;
        float up = y - 0.050 - 0.030 * sin(a + 0.9);
        float high = length(max(abs(float2(s - 0.075, up)) - float2(0.018, 0.034), float2(0.0, 0.0))) - 0.060 - knit;
        k = nearer(k, join(low, high, 0.02) * 0.8, 0);
        // The ends, from under a fold in front, to the side.
        float3 l = hung(q, -0.62);
        k = nearer(k, strip(l - float3(-0.05, 0.0, 0.0), 0.16, float2(0.105, 0.44), w.neck.w) * 0.85, 1);
        k = nearer(k, strip(l - float3(0.06, 0.0, 0.030), -0.20, float2(0.105, 0.34), w.neck.w) * 0.85, 2);
        float3 f = l - float3(0.0, 0.010, 0.105);
        f.xy = turned(f.xy, -0.35);
        k = nearer(k, (oval(f, float3(0.115, 0.165, 0.100)) - 0.010 * sin(f.x * 62.0)) * 0.75, 3);
        return k;
    }

    WearPoint bowTie(float3 q) {
        WearPoint k = {1000.0, 0};
        q.xz = q.xz / (1.0 + 0.45 * w.sway.z);
        float band = length(max(float2(abs(ring(q) - 0.012) - 0.004, abs(q.y - w.neck.x) - 0.026), float2(0.0, 0.0))) - 0.010;
        k = nearer(k, band * 0.9, 2);
        float3 l = q - float3(0.0, w.neck.x, w.neck.z + 0.060);
        l.yz = turned(l.yz, -0.22);
        l.xy = turned(l.xy, w.sway.x * 0.5);
        float x = abs(l.x);
        // Two wings, wide and puffed at their ends, gathered at the knot.
        float h = mix(0.060, 0.185, body.ease(0.0, 0.34, x));
        float puff = 0.030 + 0.045 * body.ease(0.02, 0.22, x) * body.unit(1.0 - (l.y * l.y) / (h * h));
        float fold = 0.010 * sin(l.y * 34.0 / (0.6 + 2.4 * x)) * body.ease(0.30, 0.06, x);
        float2 e = float2(x - 0.190, abs(l.y) - h + 0.035);
        float wing = length(max(float3(abs(e.x) - 0.155, e.y, abs(l.z) - puff + 0.020), float3(0.0, 0.0, 0.0))) - 0.032 - fold;
        k = nearer(k, wing * 0.75, 0);
        float3 b = abs(l - float3(0.0, 0.0, 0.020)) - float3(0.030, 0.048, 0.032);
        k = nearer(k, length(max(b, float3(0.0, 0.0, 0.0))) - 0.034, 1);
        return k;
    }

    // MARK: Behind

    WearPoint cape(float3 q) {
        WearPoint k = {1000.0, 0};
        // Put on, it closes round the body.
        q.xz = q.xz / (1.0 + 0.35 * w.sway.z);
        float a = atan2(q.x, q.z);
        float b = abs(a);
        // The ribbon in front, a clasp on it.
        float rib = length(max(float2(abs(ring(q) - 0.015) - 0.006, abs(q.y - w.neck.x) - 0.030), float2(0.0, 0.0))) - 0.012;
        k = nearer(k, max(rib, (b - 1.75) * 0.8) * 0.9, 1);
        float3 c = q - float3(0.0, w.neck.x, w.neck.z + 0.045);
        k = nearer(k, oval(c, float3(0.085, 0.085, 0.040)), 2);
        // The cloth: over the back from the shoulders, close to the body there, wider and in soft
        // folds towards the floor.
        // From the body's middle, on every body: from the head's height it would hang from the foot
        // of a low one.
        float c0 = 0.0;
        float up = max(q.y - c0, 0.0) / (w.head.w * 1.07);
        float close = sqrt(max(1.0 - up * up, 0.04));
        float t = body.unit((c0 + 0.10 - q.y) / (c0 + 1.16));
        float wide = mix(1.035, 1.36, t * (0.35 + 0.65 * t));
        float folds = 0.075 * t * sin(b * 9.0 + 2.2) + w.sway.y * 0.6 * t;
        float s = oval(q.xz, float2(w.face.w, w.face.z) * (w.face.y * wide * close)) - folds;
        float top = mix(w.neck.x + 0.05, c0 + (BODY < 2 ? 0.55 : 0.02) * w.head.w, body.ease(1.15, 1.75, b));
        float low = -1.09 + 0.045 * sin(b * 9.0 + 0.8);
        float from = mix(1.50, 1.22, t);
        float edge = max(max((from - b) * length(q.xz), q.y - top), low - q.y);
        float2 e = float2(edge + 0.02, abs(s) - 0.004);
        float sheet = length(max(e, float2(0.0, 0.0))) + min(max(e.x, e.y), 0.0) - 0.022;
        k = nearer(k, sheet * 0.60, s < 0.006 ? 0 : 3);
        return k;
    }

    // MARK: Beside, on the floor

    float3 toPiggy(float3 p) {
        p -= float3(w.stand.x, w.sway.z * 0.6 + w.pet.y * w.stand.z, w.stand.y);
        p.xz = turned(p.xz, w.stand.w);
        p /= w.stand.z;
        p.xy = turned(p.xy, w.pet.z);
        float sy = 1.0 + w.pet.x;
        return p * float3(sqrt(sy), 1.0 / sy, sqrt(sy));
    }

    // The head turns, nods and tilts round the neck.
    float3 toPiggyHead(float3 p) {
        float3 c = float3(0.0, 0.98, 0.10);
        p -= c;
        p.xz = turned(p.xz, w.petHead.x);
        p.yz = turned(p.yz, w.petHead.y);
        p.xy = turned(p.xy, w.petHead.z);
        return p + c;
    }

    // One of its eyes, in the eye's own radius: x out, y up.
    float3 toPiggyEye(float3 h) { return (float3(abs(h.x), h.y, h.z) - float3(0.285, 1.235, 0.935)) / 0.098; }

    // A piggy bank that lives: a fat body, a head with a snout and ears, four feet that trot, a coin
    // in its slot. In its own radius.
    WearPoint piggy(float3 q) {
        WearPoint k = {1000.0, 0};
        float3 p = toPiggy(q);
        float3 h = toPiggyHead(p);
        float3 m = float3(abs(h.x), h.y, h.z);
        float d = oval(p - float3(0.0, 0.98, -0.10), float3(0.86, 0.80, 0.98));
        d = join(d, oval(h - float3(0.0, 1.05, 0.42), float3(0.66, 0.62, 0.60)), 0.18);
        // The snout.
        float3 s = h - float3(0.0, 0.96 + 0.03 * w.petFace.w, 1.06);
        float sn = length(max(float2(length(s.xy * float2(0.86 + 0.06 * w.petFace.w, 1.0)) - 0.19, abs(s.z) - 0.10), float2(0.0, 0.0))) - 0.06;
        d = join(d, sn, 0.07);
        // The feet: across from each other they step together.
        float beat = sin(w.petParts.y) * (p.x * (p.z + 0.06) > 0.0 ? 1.0 : -1.0);
        float up = max(beat, 0.0) * w.petParts.z;
        float feet = capsule(float3(abs(p.x), p.y, abs(p.z + 0.06)), float3(0.42, 0.14 + up, 0.46), float3(0.40, 0.50, 0.42), 0.17);
        d = join(d, feet, 0.08);
        // The ears: leaves that lean forward, hang when it is sad and stand when it listens.
        float ears = w.petHead.w;
        float3 e = m - float3(0.43 + 0.05 * max(-ears, 0.0), 1.62 - 0.10 * max(-ears, 0.0) + 0.03 * max(ears, 0.0), 0.34);
        e.xy = turned(e.xy, 0.45 + 0.85 * max(-ears, 0.0) - 0.20 * max(ears, 0.0));
        e.yz = turned(e.yz, 0.35 - 0.20 * ears);
        float ear = oval(e, float3(0.19, 0.27, 0.075));
        d = join(d, ear, 0.05);
        k = nearer(k, d * 0.85, 0);
        // A curl of a tail.
        float3 t = p - float3(0.10 * w.petParts.x, 1.14, -1.10);
        k = nearer(k, length(float2(length(t.xy) - 0.12, t.z)) - 0.050, 0);
        // The eyes: shut, they sink in and the skin is over them.
        k = nearer(k, (length(toPiggyEye(h)) - 1.0 + 0.10 * w.petFace.x) * 0.098, 1);
        k = nearer(k, oval(float3(m.x, s.y, m.z) - float3(0.075, 0.01, 1.215), float3(0.036, 0.062, 0.030)), 2);
        // The coin, half in; the slot takes it down.
        float3 c = p - float3(0.0, 1.93 + w.petParts.w, -0.12);
        c.xz = turned(c.xz, w.pet.w);
        float coin = length(max(float2(length(c.yz) - 0.30, abs(c.x) - 0.022), float2(0.0, 0.0))) - 0.020;
        k = nearer(k, coin, 3);
        k.d *= w.stand.z * min(1.0, 1.0 + w.pet.x);
        return k;
    }


    // MARK: All of it

    bool isHat(int what) { return what < WEAR_HEADPHONES || what == WEAR_TOP_HAT || what == WEAR_SCHOLAR_CAP; }
    bool isFace(int what) { return (what >= WEAR_GLASSES && what <= WEAR_SLEEP_MASK) || what == WEAR_STAR_GLASSES; }

    // What stands beside does not move with the body.
    float3 own(float3 p) { return int(w.what.x + 0.5) == WEAR_PIGGY ? p : body.toBody(p); }

    WearPoint at(float3 q) {
        int what = int(w.what.x + 0.5);
        if (what == WEAR_GLASSES) { return glasses(q); }
        if (what == WEAR_SUNGLASSES) { return sunglasses(q); }
        if (what == WEAR_SLEEP_MASK) { return sleepMask(q); }
        if (what == WEAR_HEADPHONES) { return headphones(q); }
        if (what == WEAR_STAR_GLASSES) { return starGlasses(q); }
        if (what == WEAR_SCARF) { return scarf(q); }
        if (what == WEAR_BOW_TIE) { return bowTie(q); }
        if (what == WEAR_CAPE) { return cape(q); }
        if (what == WEAR_PIGGY) { return piggy(q); }
        float3 p = toHead(q);
        WearPoint k = {1000.0, 0};
        if (what == WEAR_PARTY_HAT) {
            k = partyHat(p);
        } else if (what == WEAR_CROWN) {
            k = crown(p);
        } else if (what == WEAR_BEANIE) {
            k = beanie(p);
        } else if (what == WEAR_TOP_HAT) {
            k = topHat(p);
        } else if (what == WEAR_SCHOLAR_CAP) {
            k = scholarCap(p);
        } else {
            k = taqiya(p);
        }
        k.d *= w.head.w;
        return k;
    }

    // In the world: the face's things are in the size of its ball, and a squashed body's space is
    // squashed too, so a step is never longer than the way.
    float distanceTo(float3 p) {
        int what = int(w.what.x + 0.5);
        float sy = 1.0 + u.shape.x;
        float size = isFace(what) ? w.face.y : 1.0;
        if (what == WEAR_PIGGY) { return at(p).d * 0.85; }
        return at(body.toBody(p)).d * (0.90 * size * min(min(sy, rsqrt(sy)), 1.0));
    }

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

    // The ram's horns of the Kazakh ornament (koshkar-muiz): a stem that parts in two, each half
    // curling out, down and in. `p` from -1 to 1 over its height; under 0 inside.
    float horns(float2 p) {
        p.x = abs(p.x);
        float2 c = p - float2(0.56, 0.16);
        float r = length(c);
        // How far along the curl, from the stem over the top.
        float t = 2.75 - atan2(c.y, c.x);
        t -= 6.2832 * floor(t / 6.2832);
        float curl = 1.0;
        for (int i = 0; i < 2; i++) {
            float s = t + 6.2832 * float(i);
            if (s < 8.8) { curl = min(curl, abs(r - (0.55 - 0.054 * s)) - mix(0.125, 0.075, s / 8.8)); }
        }
        float stem = capsule(p, float2(0.0, -0.80), float2(0.04, 0.34), 0.115);
        return min(curl, stem);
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
            p.yz = turned(p.yz, 0.10);
            float r = length(p.xz);
            float a = atan2(p.z, p.x);
            k.colour = float3(0.56, 0.06, 0.20);
            k.gloss = 0.12;
            k.cloth = 0.7;
            float inlay = 1.0;
            if (part == 0 && p.y > 0.750) {
                // Up the wall and over its edge, as the cloth goes.
                float up = (p.y - 0.74) + max(0.655 - r, 0.0) * 0.75;
                if (up < 0.36) {
                    // Horns all round, a pair in front, a lozenge between two pairs, a line under
                    // and over them.
                    float n = 9.0;
                    float f = (fract((a - 1.5708) * n / 6.2832 + 0.5) - 0.5) * 6.2832 * 0.655 / n;
                    float2 c = float2(f, up - 0.185) / 0.118;
                    float2 z = float2(abs(c.x) - 3.1416 * 0.655 / n / 0.118, c.y);
                    inlay = min(horns(c), (abs(z.x) * 1.6 + abs(z.y)) * 0.5 - 0.27);
                    inlay = min(inlay, min(abs(up - 0.042), abs(up - 0.330)) / 0.118 - 0.075);
                } else {
                    float n = 9.0;
                    float f = fract((a - 1.5708) * n / 6.2832 + 0.5) - 0.5;
                    inlay = oval(float2(f * r * 6.2832 / n, r - 0.225), float2(0.038, 0.105)) / 0.1;
                }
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
        } else if (what == WEAR_TOP_HAT) {
            k.colour = part == 0 ? float3(0.185, 0.155, 0.320) : float3(0.93, 0.27, 0.42);
            k.gloss = part == 0 ? 0.75 : 0.35;
            k.cloth = 1.0;
        } else if (what == WEAR_SCHOLAR_CAP) {
            k.colour = part == 2 ? gold : float3(0.150, 0.155, 0.330);
            k.gloss = part == 2 ? 0.45 : 0.12;
            k.cloth = 0.6;
            k.metal = part == 2 ? 0.25 : 0.0;
        } else if (what == WEAR_STAR_GLASSES) {
            k.colour = part == 0 ? float3(1.0, 0.35, 0.58) : float3(1.0, 0.55, 0.78);
            k.gloss = 0.95;
        } else if (what == WEAR_SCARF) {
            // The beanie's wool: red with cream bands.
            float3 red = float3(0.93, 0.27, 0.25);
            float a = atan2(q.x, q.z);
            float rib = 0.5 + 0.5 * sin(a * 64.0);
            float band = body.ease(0.36, 0.42, abs(fract(a * 9.0 / 6.2832) - 0.5));
            if (part == 1 || part == 2) {
                float3 l = hung(q, -0.62) - float3(part == 1 ? -0.05 : 0.06, 0.0, 0.0);
                l.xy = turned(l.xy, part == 1 ? 0.16 : -0.20);
                float end = part == 1 ? 0.44 : 0.34;
                rib = 0.5 + 0.5 * sin(l.x * 66.0);
                float up = l.y + end;
                band = max(body.ease(0.065, 0.055, abs(up - 0.150) + 0.03), body.ease(0.055, 0.045, up));
            } else if (part == 3) {
                float3 l = hung(q, -0.62);
                l.xy = turned(l.xy, -0.35);
                band = 0.0;
                rib = 0.5 + 0.5 * sin(l.x * 62.0);
            }
            k.colour = mix(red, cream, band) * (0.80 + 0.20 * rib);
            k.gloss = 0.02;
            k.cloth = 1.0;
        } else if (what == WEAR_BOW_TIE) {
            float3 teal = float3(0.05, 0.50, 0.52);
            k.colour = teal;
            k.gloss = 0.30;
            k.cloth = 0.6;
            if (part == 0) {
                float2 c = float2(abs(q.x) * 11.0, (q.y - w.neck.x) * 11.0);
                float row = floor(c.y + 0.5);
                c.x += 0.5 * (row - 2.0 * floor(row * 0.5));
                c = c - float2(floor(c.x + 0.5), floor(c.y + 0.5));
                k.colour = mix(teal, float3(1.0, 0.84, 0.46), body.ease(0.27, 0.20, length(c)));
            } else if (part == 1) {
                k.colour = teal * 0.85;
            } else {
                k.colour = teal * 0.62;
            }
        } else if (what == WEAR_CAPE) {
            k.colour = part == 0 ? float3(0.90, 0.13, 0.27) : float3(0.40, 0.16, 0.62);
            k.gloss = 0.16;
            k.cloth = 0.7;
            if (part == 1) { k.colour = float3(0.80, 0.10, 0.24); }
            if (part == 2) {
                k.colour = gold;
                k.gloss = 1.0;
                k.metal = 1.0;
                k.cloth = 0.0;
            }
        } else if (what == WEAR_PIGGY) {
            float3 p = toPiggy(q);
            float3 h = toPiggyHead(p);
            float3 skin = float3(1.0, 0.56, 0.68);
            float glad = w.petFace.y;
            k.colour = skin;
            k.gloss = 0.85;
            if (part == 0) {
                // Rosy cheeks, more so when glad, a lighter snout, the inside of the ears.
                float3 c = float3(abs(h.x) - 0.47, h.y - 1.02, h.z - 0.86);
                k.colour = mix(k.colour, float3(1.0, 0.36, 0.52), (0.65 + 0.25 * glad) * exp(-dot(c, c) * (34.0 - 10.0 * glad)));
                k.colour = mix(k.colour, float3(1.0, 0.68, 0.76), body.ease(1.10, 1.17, h.z));
                // The slot round the coin.
                float2 s = float2(p.x, max(abs(p.z + 0.12) - 0.30, 0.0));
                k.colour *= 1.0 - 0.75 * body.ease(0.075, 0.055, length(s)) * step(1.5, p.y);
                // The mouth under the snout: a smile, or open.
                if (h.z > 0.70 && h.y < 0.78) {
                    float2 o = float2(h.x, h.y - 0.655);
                    float open = w.petFace.z;
                    float smile = abs(length(o - float2(0.0, 0.17)) - 0.17) - 0.013;
                    smile = max(smile, o.y - 0.045 - 0.02 * glad);
                    float gape = (length(o / float2(0.095, 0.02 + 0.085 * open)) - 1.0) * 0.05;
                    float line = body.ease(0.010, -0.004, smile) * (1.0 - open);
                    float hole = body.ease(0.010, -0.006, gape) * body.ease(0.05, 0.25, open);
                    k.colour = mix(k.colour, float3(0.66, 0.20, 0.36), max(line * 0.85, hole));
                    k.gloss *= 1.0 - max(line, hole);
                }
            } else if (part == 1) {
                float3 e = toPiggyEye(h);
                float outward = e.x;
                e.x *= h.x < 0.0 ? -1.0 : 1.0;
                k.colour = float3(0.10, 0.07, 0.16);
                k.gloss = 0.35;
                // Two glints: it is awake.
                float glint = body.ease(0.34, 0.24, length(e.xy - float2(-0.32, 0.38)))
                    + 0.7 * body.ease(0.20, 0.12, length(e.xy - float2(0.34, -0.32)));
                k.colour = mix(k.colour, float3(1.0, 1.0, 1.0), min(glint, 1.0));
                // The lid comes down over it, its outer end lower when the ears hang (sad, not cross);
                // shut, a line is left: an arch when glad.
                float shut = w.petFace.x;
                float droop = clamp(-w.petHead.w, 0.0, 1.0) * (1.0 - shut);
                float lid = body.ease(-0.10, 0.10, e.y + 0.9 * droop * outward - 1.15 + 2.3 * shut);
                k.colour = mix(k.colour, skin * 0.97, lid);
                k.gloss = mix(k.gloss, 0.25, lid);
                float way = glad > 0.5 ? 1.0 : -1.0;
                float2 a = float2(e.x, e.y * way + 0.62);
                float lash = max(abs(length(a) - 0.86) - 0.20, 0.30 - a.y);
                k.colour = mix(k.colour, float3(0.13, 0.05, 0.13), body.ease(0.05, -0.05, lash) * body.ease(0.80, 0.96, shut));
            } else if (part == 2) {
                k.colour = float3(0.80, 0.28, 0.42);
                k.gloss = 0.1;
            } else {
                k.colour = gold;
                k.metal = 1.0;
                k.gloss = 1.0;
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
                float2 e = float2(abs(a.x) - span * 0.98, a.y + span * 0.06);
                float line = span * 0.080;
                float R = span * 0.56;
                float2 c = float2(0.0, R * 0.62);
                // An arc with round ends.
                float2 o = e - c;
                float t0 = clamp(atan2(o.x, -o.y), -1.05, 1.05);
                float sewn = length(o - float2(sin(t0), -cos(t0)) * R) - line;
                for (int i = -1; i < 2; i++) {
                    float t = float(i) * 0.66;
                    float2 way = float2(sin(t), -cos(t));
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
        float front = body.softbox(r, normalize(float3(-0.25, 0.10, 0.95)), 0.55, 0.30, 0.35);
        c = mix(c, min(k.colour * (0.66 + 0.56 * band + 0.42 * front) * open + k.colour * k.colour * 0.08, white), k.metal * 0.80);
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
        // Cloth and wool met at a slant: near enough is there.
        float enough = int(w.what.x + 0.5) >= WEAR_SCARF ? max(px * 0.4, 0.0015) : 0.0015;
        for (int i = 0; i < 56; i++) {
            float d = distanceTo(ro + rd * t);
            if (d < near) {
                near = d;
                nearAt = t;
            }
            if (d < enough) {
                hit = t;
                break;
            }
            t += d;
            if (t > end) { break; }
        }
        float cover = 1.0;
        // The steps ran out beside a fold: it is there.
        if (hit > 999.0 && t <= end && near < 0.03) { hit = nearAt; }
        if (hit > 999.0) {
            cover = body.ease(px * 1.2, 0.0, near);
            if (cover > 0.0) { hit = nearAt; }
        }

        // Neither the thing nor its shadow comes near this pixel.
        bool isBeside = int(w.what.x + 0.5) == WEAR_PIGGY;
        if (hit > 999.0 && near > 0.38 && !isBeside) { return none; }

        // The body, near it: up to the thing, if that is what shows.
        float wall = 1000.0;
        t = isBeside ? end + 1.0 : start;
        if (cover >= 1.0) { end = min(end, hit); }
        for (int i = 0; i < 40 && t <= end; i++) {
            float d = body.distanceTo(ro + rd * t);
            if (d < 0.003) {
                wall = t;
                break;
            }
            t += d * 0.9;
            if (t > end) { break; }
        }

        float4 col = none;
        if (isBeside) {
            // Its own shadow on the floor.
            if (rd.y < -0.001 && hit > 999.0) {
                float3 g = ro + rd * (-ro.y / rd.y);
                float2 o = (g.xz - w.stand.xy) / (w.stand.z * 1.05);
                float r2 = dot(o, o);
                float sh = 0.34 * exp(-r2 * 1.5) * body.ease(1.9, 1.0, length(o)) * w.what.y / (1.0 + 1.4 * max(w.pet.y, 0.0));
                col = float4(u.tone0.xyz * (0.20 * (1.0 - dark) * sh), sh);
            }
        }
        if (wall < 999.0 && (wall < hit || cover < 1.0)) {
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
            float3 bp = own(p);
            int part = at_part(bp);
            WearLook k = lookOf(bp, part);
            float3 c = shade(p, n, rd, k);
            float a = cover;
            int what = int(w.what.x + 0.5);
            if (what == WEAR_GLASSES && part == 1) {
                // A clear lens: a little light in it, a glint across.
                float span;
                float3 l = toFace(bp, span);
                float streak = body.ease(0.055, 0.035, abs(l.x - l.y * 0.55 + span * 1.20))
                    + body.ease(0.055, 0.035, abs(l.x - l.y * 0.55 - span * 0.94));
                a *= 0.07 + 0.22 * streak;
                c = float3(1.0, 1.0, 1.0);
            }
            if (what == WEAR_STAR_GLASSES && part == 1) {
                float span;
                float3 l = toFace(bp, span);
                a *= 0.17 + 0.30 * body.ease(0.05, 0.03, abs(l.x - l.y * 0.55 + span * 0.62) - 0.01);
            }
            if (wall < hit - 0.02) {
                // Behind the wall: seen through clear glass, hidden by jelly and fire.
#if BODY == 0 || BODY == 1
                // A hat's far edge only just shows, or it would read as a shadow on the brow.
                float back = what == WEAR_HEADPHONES ? 0.24 : 0.42;
                if (isHat(what)) { back = 0.14; }
                if (what == WEAR_SCARF || what == WEAR_BOW_TIE) { back = 0.07; }
                if (what == WEAR_CAPE) {
                    // Clear behind the face, so the eyes read.
                    float3 o = body.toBody(ro + rd * wall);
                    back = 0.40 * body.ease(0.62, 0.98, length(o)) * body.ease(0.10, 0.75, abs(o.x));
                    back *= body.ease(0.12, -0.40, o.y);
                    if (BODY == 1) { back *= 0.5; }
                }
                a *= back;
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
