"""Synthesises every sound in the game, so no recording has to be licensed.

Run:  python3 make_audio.py
"""
from pathlib import Path
import wave
import numpy as np

SR = 32000
OUT = Path(__file__).resolve().parents[2] / "assets" / "audio"
rng = np.random.default_rng(3)


def t(sec): return np.arange(int(SR * sec)) / SR
def hz(semi, base=146.83): return base * 2 ** (semi / 12)      # base note: D3
def env(n, attack, decay): x = np.arange(n) / SR; return np.minimum(1, x / attack) * np.exp(-x / decay)


def lowpass(x, cut):
    f = np.fft.rfftfreq(len(x), 1 / SR); return np.fft.irfft(np.fft.rfft(x) / np.sqrt(1 + (f / cut) ** 6), len(x))


def mix(length, *parts):
    out = np.zeros(int(SR * length))
    for at, x, vol in parts:
        i = int(at * SR); x = x[:max(0, len(out) - i)]; out[i:i + len(x)] += x * vol
    return out


def room(x, sec=.9, wet=.22):
    ir = rng.standard_normal(int(SR * sec)) * np.exp(-t(sec) / (sec / 5)); ir = lowpass(ir, 3500); n = len(x) + len(ir)
    w = np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(ir, n), n); w /= np.abs(w).max() + 1e-9
    return np.concatenate([x, np.zeros(len(ir))]) + wet * w * np.abs(x).max()


def drum(pitch=70, sec=.5, slap=.3):
    x = t(sec); f = pitch * (1 + 1.4 * np.exp(-x * 38)); body = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-x / (sec * .3))
    return body + slap * lowpass(rng.standard_normal(len(x)), 2600) * np.exp(-x * 70)


def bell(f, sec=1.4):
    x = t(sec); return sum(a * np.sin(2 * np.pi * f * r * x) * np.exp(-x * d) for r, a, d in ((1, 1, 3), (2.01, .5, 4.5), (2.76, .35, 6), (5.4, .15, 11))) * np.minimum(1, x * 400)


def pluck(f, sec=2.2, bright=.5):
    n = int(SR / f); buf = lowpass(rng.uniform(-1, 1, max(n, 8) * 4), 5000)[:n]; out = np.empty(int(SR * sec)); 
    for i in range(0, len(out), n):   # one string period at a time
        out[i:i + n] = buf[:len(out[i:i + n])]; buf = (.996 * (bright * buf + (1 - bright) * np.roll(buf, 1)))
    return out * np.minimum(1, t(sec) * 300)


def flute(f, sec, bend=0):
    x = t(sec); vib = 1 + .006 * np.sin(2 * np.pi * 5.2 * x) * np.minimum(1, x * 2.5); f0 = f * vib * 2 ** (bend * np.exp(-x * 14) / 12); p = 2 * np.pi * np.cumsum(f0) / SR
    e = np.minimum(1, x / .07) * np.minimum(1, (sec - x) / .12); return (np.sin(p) + .32 * np.sin(2 * p) + .1 * np.sin(3 * p) + .05 * lowpass(rng.standard_normal(len(x)), 5000)) * e


def conch(sec=1.8):
    x = t(sec); f = 233 * (1 + .05 * np.minimum(1, x * 3)); p = 2 * np.pi * np.cumsum(f) / SR; e = np.minimum(1, x / .18) * np.minimum(1, (sec - x) / .45)
    return lowpass(sum(np.sin(k * p + .3 * np.sin(p)) / k ** 1.1 for k in range(1, 9)), 2400) * e


def save(folder, name, x, peak=.8):
    x = x / (np.abs(x).max() + 1e-9) * peak; p = OUT / folder; p.mkdir(parents=True, exist_ok=True)
    with wave.open(str(p / f"{name}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes())


def effects():
    s = lambda n, x, p=.8: save("sfx", n, x, p)
    s("gate_good", room(mix(.8, (0, bell(hz(12), .8), 1), (.07, bell(hz(16), .7), .9), (.14, bell(hz(19), .6), .9)), .6))
    s("gate_bad", room(mix(.7, (0, flute(hz(3), .3, 2), .8), (.16, flute(hz(-2), .45, 2), .9), (0, drum(60), .5)), .5))
    s("hit", mix(.25, (0, drum(130, .22, .9), 1)), .7)
    s("stone", mix(.3, (0, drum(190, .16, 1.3), 1), (.03, lowpass(rng.standard_normal(6000), 900) * np.exp(-np.arange(6000) / 900), .8)), .7)
    s("cage_open", room(mix(.6, (0, drum(230, .12, 1.6), 1), (.05, drum(180, .15, 1.6), .8), (.12, bell(hz(19), .5), .5)), .4))
    s("slam", room(mix(1.2, (0, drum(38, 1.1, .8), 1), (0, lowpass(rng.standard_normal(SR), 220) * np.exp(-t(1) * 5), 2.2)), .9))
    s("thunder", room(mix(2, (0, lowpass(rng.standard_normal(SR * 2), 420) * env(SR * 2, .004, .45), 3), (0, rng.standard_normal(3000) * np.exp(-np.arange(3000) / 500), .35)), 1.3, .5))
    s("bow", mix(.35, (0, pluck(210, .3, .4), 1), (.02, lowpass(rng.standard_normal(9000), 3000) * env(9000, .05, .07), .35)), .6)
    s("conch", room(conch(), 1.2, .4))
    s("win", room(mix(3, *[(i * .15, bell(hz(n), 1.4), 1) for i, n in enumerate((12, 16, 19, 24, 19, 24, 28))], (0, drum(80, .5), .8), (.45, drum(80, .5), .8), (.9, drum(60, .8), 1)), 1.2))
    s("lose", room(mix(1.9, (0, flute(hz(9), .5), .8), (.45, flute(hz(7), .5), .8), (.9, flute(hz(2), .9, 1), .9)), 1))
    s("tap", mix(.12, (0, drum(420, .1, .5), 1)), .5)
    s("lotus", room(mix(1.2, *[(i * .06, bell(hz(n), 1), 1) for i, n in enumerate((24, 28, 31, 33, 36))]), 1))


def loop(bars, bpm, melody, beat, drone, low=0):
    """One seamless loop: string drone, dhol pattern and a flute line in raag Bhupali or Durga."""
    step = 60 / bpm / 2; total = bars * 8 * step; n = int(total * SR); out = np.zeros(n)
    def put(at, x, v):
        i = np.arange(len(x)) + int(at * SR); np.add.at(out, i % n, x * v)
    for b in range(bars * 2):
        for k, semi in enumerate(drone): put(b * 4 * step + k * step, pluck(hz(semi + low - 12), 2.6), .3)
    kinds = {"D": (62, .55, .35, .85), "d": (95, .3, .4, .5), "t": (230, .13, 1.1, .3), "k": (320, .08, 1.4, .2)}
    for b in range(bars):
        for k, c in enumerate(beat[b % len(beat)]):
            if c in kinds: p, s, sl, v = kinds[c]; put((b * len(beat[0]) + k) * step * 8 / len(beat[0]), drum(p, s, sl), v)
    at = 0
    for semi, length in melody:
        if semi is not None: put(at * step, flute(hz(semi + low + 12), length * step * .98, rng.choice([0, -1, 1])), .23)
        at += length
    wet = room(np.tile(out, 2), 1.6, .3)[n:2 * n]
    return wet


def music():
    D = ["D.tkd.tk", "D.tkdDt.", "D.tkd.tk", "DtkDdtkt"]
    save("music", "march", loop(16, 104, [(0, 3), (2, 1), (4, 4), (7, 3), (9, 1), (7, 4), (12, 3), (9, 1), (7, 2), (4, 2), (2, 6), (None, 2), (4, 2), (7, 2), (9, 4), (12, 3), (14, 1), (12, 4), (9, 2), (7, 2), (4, 2), (2, 2), (0, 6), (None, 2),
         (7, 2), (9, 2), (12, 4), (14, 3), (16, 1), (14, 4), (12, 2), (9, 2), (12, 2), (9, 2), (7, 6), (None, 2), (4, 1), (2, 1), (4, 2), (7, 4), (4, 2), (2, 2), (0, 8), (None, 8)], D, (7, 12, 12, 0)), .7)
    B = ["D.DtD.dk", "D.DtDDtk", "D.DtD.dk", "DdDdDtDt"]
    save("music", "battle", loop(12, 124, [(0, 4), (3, 4), (5, 2), (3, 2), (0, 4), (7, 4), (8, 2), (7, 2), (5, 4), (3, 4), (0, 8), (None, 8), (12, 4), (10, 2), (8, 2), (7, 8), (5, 2), (7, 2), (5, 2), (3, 2), (0, 8), (None, 8)], B, (0, 7, 12, 0), -2), .75)


if __name__ == "__main__":
    effects(); music()
    print("made", len(list(OUT.rglob("*.wav"))), "sounds")
