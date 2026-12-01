#!/usr/bin/env python3
"""Sons 8-bit générés en code -> assets/sfx/*.wav"""
import math, random, struct, wave
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets" / "sfx"
OUT.mkdir(parents=True, exist_ok=True)
SR = 22050


def save(name, samples):
    with wave.open(str(OUT / f"{name}.wav"), "w") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 30000)) for s in samples))


def tone(freq, dur, vol=0.5, shape="sq", slide=0.0, decay=3.0):
    n = int(SR * dur); out = []; ph = 0.0
    for i in range(n):
        t = i / n
        f = freq + slide * t
        ph += f / SR
        if shape == "sq":
            v = 1.0 if (ph % 1.0) < 0.5 else -1.0
        elif shape == "tri":
            v = 4 * abs((ph % 1.0) - 0.5) - 1
        elif shape == "noise":
            v = random.uniform(-1, 1)
        else:
            v = math.sin(2 * math.pi * ph)
        out.append(v * vol * math.exp(-decay * t))
    return out


def seq(*parts):
    r = []
    for p in parts:
        r += p
    return r


random.seed(3)
save("click", tone(880, 0.05, 0.4, "sq", decay=5))
save("hover", tone(1320, 0.025, 0.2, "sq", decay=4))
save("coin", seq(tone(988, 0.06, 0.4), tone(1319, 0.18, 0.4, decay=5)))
save("win", seq(*[tone(f, 0.09, 0.4, "sq", decay=2) for f in (523, 659, 784, 1047)]))
save("jackpot", seq(*[tone(f, 0.08, 0.4, "sq", decay=1.5) for f in (523, 659, 784, 1047, 784, 1047, 1319, 1568)]))
save("lose", tone(220, 0.25, 0.4, "tri", slide=-120, decay=3))
save("spin", seq(*[tone(300 + 40 * (i % 4), 0.03, 0.2, "sq", decay=2) for i in range(10)]))
save("error", seq(tone(180, 0.1, 0.4, "sq", decay=1), tone(140, 0.18, 0.4, "sq", decay=2)))
save("break", seq(tone(120, 0.3, 0.5, "noise", decay=4), tone(90, 0.2, 0.4, "tri", slide=-50)))
save("spark", tone(2000, 0.09, 0.25, "noise", decay=6))
save("repair", seq(tone(660, 0.06, 0.4), tone(880, 0.06, 0.4), tone(1320, 0.14, 0.4, decay=4)))
save("mop", tone(300, 0.12, 0.2, "noise", decay=3))
save("ding", tone(1568, 0.3, 0.35, "sin", decay=5))
save("angry", seq(tone(330, 0.1, 0.4, "sq", decay=1), tone(262, 0.2, 0.4, "sq", decay=2)))
save("door", seq(tone(500, 0.06, 0.3, "sq"), tone(750, 0.1, 0.3, "sq", decay=5)))
save("buy", seq(tone(523, 0.07, 0.4), tone(784, 0.07, 0.4), tone(1047, 0.2, 0.4, decay=4)))
save("newday", seq(*[tone(f, 0.14, 0.35, "tri", decay=1.5) for f in (392, 523, 659, 784)]))
save("zap", tone(60, 1.0, 0.18, "noise", decay=1.5))
print("sfx ok")
