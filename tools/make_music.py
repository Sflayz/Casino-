#!/usr/bin/env python3
"""Musique lo-fi du Taudis + ambiance de salle, générées en code -> assets/music/*.wav
taudis.wav : 8 s de crépitements (quasi-silence), puis boucle lo-fi (Am7 Dm7 G7 Cmaj7), bouclable.
ambiance.wav : bourdonnement de néons, ventilation, cliquetis lointains. Boucle de 20 s."""
import wave
from pathlib import Path
import numpy as np

OUT = Path(__file__).resolve().parent.parent / "assets" / "music"
OUT.mkdir(parents=True, exist_ok=True)
SR = 22050
rng = np.random.default_rng(7)


def save(name, x):
    x = np.clip(x, -1, 1)
    with wave.open(str(OUT / f"{name}.wav"), "w") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 30000).astype("<i2").tobytes())


def crackle(n, density, vol):
    x = np.zeros(n)
    idx = np.where(rng.random(n) < density)[0]
    x[idx] = rng.uniform(-1, 1, len(idx)) * vol * rng.random(len(idx)) ** 2
    # petit filtre pour un son de vinyle (pas de clics durs)
    k = np.array([0.5, 0.35, 0.15])
    return np.convolve(x, k, mode="same")


def lowpass(x, a):
    y = np.zeros_like(x); s = 0.0
    for i, v in enumerate(x):
        s += a * (v - s); y[i] = s
    return y


def note(f, dur, vol, decay=2.2, det=0.004):
    n = int(SR * dur); t = np.arange(n) / SR
    env = np.minimum(1.0, t / 0.02) * np.exp(-decay * t)
    s = np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * f * 2 * (1 + det) * t) * np.exp(-4 * t) + 0.25 * np.sin(2 * np.pi * f * 3 * t) * np.exp(-6 * t)
    return s * env * vol


def hz(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def lofi():
    bpm = 74; beat = 60 / bpm; bar = 4 * beat
    chords = [(57, [57, 60, 64, 67]), (50, [62, 65, 69, 72]), (55, [59, 62, 65, 69]), (48, [60, 64, 67, 71])]
    n = int(SR * bar * len(chords) * 2)
    x = np.zeros(n)
    for rep in range(2):
        for ci, (root, notes) in enumerate(chords):
            t0 = int(SR * bar * (rep * len(chords) + ci))
            for i, m in enumerate(notes):
                off = int(SR * (0.01 * i + rng.uniform(0, 0.012)))
                nn = note(hz(m), bar * 1.1, 0.16, 1.4)
                x[t0 + off:t0 + off + len(nn)] += nn[:n - t0 - off]
            for b in range(4):
                if b in (0, 2):
                    nb = note(hz(root - 12), beat * 1.6, 0.30, 3.0, 0.0)
                    o = t0 + int(SR * beat * b)
                    x[o:o + len(nb)] += nb[:n - o]
                if rep == 1 or ci % 2 == 1:
                    if b % 2 == 1:   # caisse claire douce sur les temps 2 et 4
                        nl = int(SR * 0.12); sn = rng.uniform(-1, 1, nl) * np.exp(-np.arange(nl) / SR * 30) * 0.12
                        o = t0 + int(SR * beat * b); x[o:o + nl] += sn[:n - o]
            for b in range(8):    # charleston léger
                nl = int(SR * 0.04); h = rng.uniform(-1, 1, nl) * np.exp(-np.arange(nl) / SR * 90) * 0.04
                o = t0 + int(SR * beat * b / 2); x[o:o + nl] += h[:n - o]
    x = lowpass(x, 0.35)            # son étouffé
    wob = 1 + 0.004 * np.sin(2 * np.pi * 0.4 * np.arange(n) / SR)   # wow & flutter de cassette
    idx = np.clip((np.cumsum(wob) - wob[0]).astype(int), 0, n - 1)
    x = x[idx]
    x += crackle(n, 0.0006, 0.05)
    return x / max(1e-6, np.abs(x).max()) * 0.8


def taudis():
    intro = crackle(SR * 8, 0.0003, 0.06)
    loop = lofi()
    fade = np.linspace(0, 1, SR * 3)
    loop[:len(fade)] *= fade     # entrée progressive
    return np.concatenate([intro, loop])


def ambiance():
    n = SR * 20; t = np.arange(n) / SR
    hum = 0.05 * np.sin(2 * np.pi * 100 * t) + 0.025 * np.sin(2 * np.pi * 200 * t) + 0.012 * np.sin(2 * np.pi * 300 * t)
    hum *= 1 + 0.12 * np.sin(2 * np.pi * 0.25 * t)
    air = lowpass(rng.uniform(-1, 1, n), 0.04) * 0.5
    clicks = crackle(n, 0.00012, 0.30)
    x = hum + air + clicks
    # boucle sans raccord : fondu enchaîné sur 1 s
    f = SR
    x[:f] = x[:f] * np.linspace(0, 1, f) + x[-f:] * np.linspace(1, 0, f)
    x = x[:-f]
    return x / max(1e-6, np.abs(x).max()) * 0.6


if __name__ == "__main__":
    save("taudis", taudis())
    save("ambiance", ambiance())
    print("ok")
