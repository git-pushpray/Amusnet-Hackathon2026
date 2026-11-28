"""Generates the far-off sounds that play when a destiny chain grows, before its consequence is seen.

Run from the repo root: python tools/gen_distant_sfx.py (standard library only)
Writes assets/audio/sfx/distant_apocalypse.wav (a low rumble under a faint siren) and
assets/audio/sfx/distant_miracle.wav (a far crowd cheer with a few bells). Both are low-passed so
they sound far away; street.gd plays them quietly.
"""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
SECONDS = 3.5
OUT = Path("assets/audio/sfx")
N = int(RATE * SECONDS)


def lowpass(samples, hz):
    k = 1.0 - math.exp(-2.0 * math.pi * hz / RATE)
    out, y = [], 0.0
    for s in samples:
        y += k * (s - y)
        out.append(y)
    return out


def envelope(i, attack, release):
    t = i / RATE
    return min(1.0, t / attack) * min(1.0, (SECONDS - t) / release)


def write(name, samples):
    peak = max(abs(s) for s in samples) or 1.0
    with wave.open(str(OUT / name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(s / peak * 0.6 * 32767)) for s in samples))


def apocalypse():
    noise = [random.uniform(-1, 1) for _ in range(N)]
    rumble = lowpass(lowpass(noise, 60), 90)
    siren, phase = [], 0.0
    for i in range(N):
        t = i / RATE
        phase += 2 * math.pi * (620 + 180 * math.sin(2 * math.pi * 0.45 * t)) / RATE
        siren.append(math.sin(phase) * 0.06)
    siren = lowpass(siren, 900)
    return [(rumble[i] * 4.0 + siren[i]) * envelope(i, 1.0, 1.2) for i in range(N)]


def miracle():
    noise = [random.uniform(-1, 1) for _ in range(N)]
    band = [a - b for a, b in zip(lowpass(noise, 2200), lowpass(noise, 350))]
    swells = [(random.uniform(0, SECONDS), random.uniform(0.3, 0.8)) for _ in range(9)]
    cheer = []
    for i in range(N):
        t = i / RATE
        level = 0.4 + sum(math.exp(-((t - at) / width) ** 2) for at, width in swells)
        cheer.append(band[i] * level)
    bells = [0.0] * N
    for at, hz in [(0.35, 880.0), (0.9, 1046.5), (1.45, 1318.5), (2.2, 1046.5)]:
        start = int(at * RATE)
        for i in range(start, N):
            t = (i - start) / RATE
            ring = math.exp(-t * 2.5)
            bells[i] += ring * 0.25 * sum(
                math.sin(2 * math.pi * hz * m * t) / m for m in (1.0, 2.76, 5.4))
    mix = lowpass([cheer[i] + bells[i] for i in range(N)], 2500)
    return [mix[i] * envelope(i, 0.6, 1.2) for i in range(N)]


if __name__ == "__main__":
    random.seed(7)
    write("distant_apocalypse.wav", apocalypse())
    write("distant_miracle.wav", miracle())
