"""Paints every tileable surface texture used by the game.

Surface maps are packed so one texture does the work of three:
  R = colour detail (0.5 is neutral)   G, B = normal map x, y   A = height
Cut-out maps (leaf, frond) keep their shape in A.
Run:  python3 make_textures.py
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

N = 512
OUT = Path(__file__).resolve().parents[2] / "assets" / "textures"
rng = np.random.default_rng(7)
fy, fx = np.meshgrid(np.fft.fftfreq(N) * N, np.fft.fftfreq(N) * N, indexing="ij")
yy, xx = np.mgrid[0:N, 0:N]


def norm(a):
    lo, hi = np.percentile(a, [0.5, 99.5])
    return np.clip((a - lo) / (hi - lo), 0, 1)


def noise(lo, hi, power=1.0, stretch=(1.0, 1.0)):
    """Tileable noise holding only the wave counts between lo and hi."""
    r = np.hypot(fx * stretch[0], fy * stretch[1])
    band = np.where((r >= lo) & (r <= hi), 1 / np.maximum(r, 1) ** power, 0)
    return norm(np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * band).real)


def cells(count, stretch=1.0, jitter=1.0):
    """Tileable cell pattern. Returns nearest distance, border distance and cell id."""
    g = int(np.sqrt(count))
    gy, gx = np.mgrid[0:g, 0:g]
    p = np.stack([(gx + .5 + jitter * (rng.random((g, g)) - .5) + .25 * (gy % 2)).ravel(), (gy + .5 + jitter * (rng.random((g, g)) - .5)).ravel()], 1) * N / g
    d1 = np.full((N, N), 1e9); d2 = d1.copy(); who = np.zeros((N, N), int)
    for i, (px, py) in enumerate(p):
        dx = np.abs(xx - px) % N; dx = np.minimum(dx, N - dx)
        dy = np.abs(yy - py) % N; dy = np.minimum(dy, N - dy) * stretch
        d = np.hypot(dx, dy)
        near = d < d1
        d2 = np.where(near, d1, np.minimum(d2, d)); who = np.where(near, i, who); d1 = np.where(near, d, d1)
    return d1 * g / N, (d2 - d1) * g / N, who


def pack(name, height, detail, bump):
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * bump
    dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * bump
    inv = 1 / np.sqrt(dx * dx + dy * dy + 1)
    out = np.stack([detail, .5 - dx * inv * .5, .5 - dy * inv * .5, height], -1)
    Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8), "RGBA").save(OUT / f"{name}.png")


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def stack(name, layers):
    """Joins maps into one strip. Godot imports it as a texture array, so one material can pick any of them."""
    Image.fromarray(np.concatenate([np.asarray(Image.open(OUT / f"{n}.png")) for n in layers]), "RGBA").save(OUT / f"{name}.png")


def surfaces():
    fine, mid, big = noise(40, 200, .6), noise(8, 60, 1), noise(1, 10, 1.2)
    d1, edge, who = cells(900)
    pebble = np.clip(1 - d1 * 1.7, 0, 1) * (rng.random(900)[who] > .72)
    h = norm(.5 * mid + .3 * fine + .25 * big + .9 * np.sqrt(pebble))
    pack("soil", h, .28 + .3 * mid + .2 * fine + .16 * pebble * (.4 + rng.random(900)[who]), 6)

    # Grass: thousands of short strokes, drawn with wrap-around
    im = Image.new("L", (N, N), 60); dr = ImageDraw.Draw(im)
    for i in range(15000):
        x, y = rng.random(2) * N; a = rng.normal(0, .6); l = rng.uniform(8, 22); c = int(60 + 180 * i / 15000 * rng.uniform(.7, 1.05))
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                if -30 < x + ox < N + 30 and -30 < y + oy < N + 30:
                    dr.line([x + ox, y + oy, x + ox + np.sin(a) * l, y + oy - np.cos(a) * l], fill=c, width=2)
    g = np.asarray(im, float) / 255
    pack("grass", norm(g), .2 + .55 * g + .12 * big, 4)

    ripple = .5 + .5 * np.sin((yy / N * 14 + (noise(1, 5, 1.5) - .5) * 2.6) * 2 * np.pi)
    pack("sand", norm(.55 * ripple + .3 * fine + .4 * big), .4 + .14 * ripple + .16 * fine, 4)

    d1, edge, who = cells(49, 1.0, .75)
    slab = smooth(.03, .16, edge + .05 * (mid - .5)); lvl = rng.random(49)[who]
    crack = smooth(.0, .035, np.abs(noise(3, 40, 1.4) - .5))
    h = norm(slab * (.75 + .2 * lvl) + .12 * mid + .05 * fine - .08 * (1 - crack))
    pack("paving", h, (.2 + .26 * slab + .16 * lvl * slab + .16 * mid) * (.8 + .2 * crack), 7)

    strata = noise(3, 60, 1.2, (.35, 1.6)); ridge = 1 - np.abs(noise(2, 40, 1.3) - .5) * 2
    crack = smooth(0, .05, np.abs(noise(2, 30, 1.5) - .5))
    h = norm(.6 * strata + .5 * ridge ** 3 * -1 + .3 * mid + .12 * fine + .35 * crack)
    pack("rock", h, .22 + .3 * h + .16 * fine + .1 * big, 7)

    # Carved stone blocks for temples: fine grain with weathering and chips
    chips = smooth(.62, .75, noise(6, 50, .8))
    h = norm(.7 * fine + .5 * mid - .6 * chips)
    pack("stone", h, .34 + .16 * fine + .2 * big + .1 * mid - .1 * chips, 4)

    warp = noise(1, 6, 1.4) * 3
    grain = .5 + .5 * np.sin((xx / N * 22 + warp) * 2 * np.pi); streak = noise(6, 220, .5, (1, 9))
    plank = np.abs((xx / N * 4) % 1 - .5) * 2; gap = 1 - smooth(.93, .99, plank)
    pack("wood", norm((.35 * grain + .75 * streak) * gap + gap), (.2 + .16 * grain + .38 * streak) * (.55 + .45 * gap), 5)

    t = 64; wx, wy = xx * t / N * np.pi * 2 / 2, yy * t / N * np.pi * 2 / 2
    weave = np.where((np.floor(xx * t / N) + np.floor(yy * t / N)) % 2 == 0, np.abs(np.sin(wx)), np.abs(np.sin(wy)))
    pack("cloth", norm(weave + .2 * fine), .36 + .18 * weave + .16 * big, 3)

    d1, edge, who = cells(196, 1, .5)
    pack("gold", norm(np.clip(1 - d1, 0, 1) + .15 * fine), .42 + .16 * mid, 4)

    # Hair strands run down the picture
    strand = .6 * noise(10, 256, .35, (1, 14)) + .4 * noise(4, 90, .7, (1, 9))
    pack("fur", norm(strand), .1 + .8 * norm(strand), 5)

    wave = .5 * noise(2, 14, 1.2) + .3 * noise(8, 40, 1.2) + .2 * noise(30, 120, 1)
    pack("water", norm(wave), .5 + .5 * smooth(.62, .8, norm(wave)), 14)

    soft = np.stack([noise(1, 60, 1.6), noise(4, 100, 1.4), noise(10, 200, .8), noise(1, 200, 2)], -1)
    Image.fromarray((soft * 255).astype(np.uint8), "RGBA").save(OUT / "noise.png")


def cutouts():
    s = 1024
    im = Image.new("RGBA", (s, s), (120, 120, 120, 0)); dr = ImageDraw.Draw(im)

    def leaf(cx, cy, a, l, w, tone):
        ax, ay = np.sin(a), -np.cos(a); u = np.linspace(0, 1, 15); wid = w * np.sin(np.pi * u ** .75) * (1 - .25 * u)
        mx, my = cx + ax * l * u, cy + ay * l * u
        left = list(zip(mx - ay * wid, my + ax * wid)); right = list(zip(mx + ay * wid, my - ax * wid))
        for side, k in ((left, 1.0), (right, .84)):
            c = int(255 * tone * k); dr.polygon(side + list(zip(mx, my))[::-1], fill=(c, c, c, 255))
        c = int(min(255, 255 * tone * 1.18)); dr.line(list(zip(mx, my)), fill=(c, c, c, 255), width=5)

    for i in range(5):  # twigs, then the leaves over them
        a = i * 1.257 + .3; dr.line([s / 2, s / 2, s / 2 + np.sin(a) * 330, s / 2 - np.cos(a) * 330], fill=(95, 80, 70, 255), width=12)
    for i in range(46):
        a = i * 2.39996; r = 330 * np.sqrt(i / 46)
        leaf(s / 2 + np.sin(a) * r, s / 2 - np.cos(a) * r, a + rng.normal(0, .5), rng.uniform(120, 165), rng.uniform(30, 42), rng.uniform(.55, .86))
    im.resize((N // 2, N // 2), Image.LANCZOS).save(OUT / "leaf.png")

    w, h = 256, 1024
    im = Image.new("RGBA", (w, h), (120, 120, 120, 0)); dr = ImageDraw.Draw(im)
    for i in range(46):
        y = 40 + i * 21
        for sg in (-1, 1):
            c = int(rng.uniform(140, 225)); x1 = w / 2 + sg * (w / 2 - 4); dr.polygon([(w / 2, y + 20), (w / 2, y + 2), (x1, y - 34 + rng.uniform(-8, 8))], fill=(c, c, c, 255))
    dr.line([w / 2, 0, w / 2, h], fill=(235, 225, 190, 255), width=10)
    im.resize((128, 512), Image.LANCZOS).save(OUT / "frond.png")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    surfaces(); cutouts()
    stack("prop_layers", ["stone", "wood", "cloth", "gold"])   # the order matches shaders/prop.gdshader
    print("painted", len(list(OUT.glob("*.png"))), "textures")
