"""Synthesises the soft peck tick: a crow's beak tapping a walnut in its shell.

Run from the repo root: py -3 tools/gen_walnut_tick.py
Writes assets/audio/sfx/walnut_tick.wav (mono, 44.1 kHz, 16-bit). Standard library only.

The sound is built from what you hear when keratin taps a dry, hollow shell:
- a 1-2 ms contact click (bright filtered noise),
- the shell's inharmonic wooden modes, each decaying in 10-40 ms,
- a low hollow "tok" from the air inside the shell,
- the loose kernel rattling once against the inside, about 9 ms later.
A fixed seed keeps the file identical between runs.
"""
import array
import math
import random
import wave

RATE = 44100
LENGTH = 0.12  # seconds
PEAK_DB = -9.0  # softer than crow_peck.ogg (-3 dBFS), which plays on the knock-loose peck
OUT = "assets/audio/sfx/walnut_tick.wav"

# (frequency Hz, amplitude, decay time constant s): dry walnut shell modes plus the cavity tok
MODES = [
    (640, 0.55, 0.022),   # hollow body
    (1180, 1.00, 0.016),
    (1910, 0.80, 0.012),
    (2790, 0.60, 0.009),
    (3960, 0.40, 0.006),
    (5380, 0.25, 0.004),
]


def strike(n, start, gain, rng):
    """One beak-on-shell hit starting at sample `start`."""
    out = [0.0] * n
    for f, a, tau in MODES:
        f *= 1 + rng.uniform(-0.03, 0.03)
        phase = rng.uniform(0, 2 * math.pi)
        for i in range(start, n):
            t = (i - start) / RATE
            env = math.exp(-t / tau) * min(1.0, t / 0.0004)  # 0.4 ms attack: no digital click
            if env < 1e-4:
                break
            out[i] += gain * a * env * math.sin(2 * math.pi * f * t + phase)
    # contact click: noise through a one-pole high-pass, 1.5 ms decay
    prev_x = prev_y = 0.0
    for i in range(start, min(n, start + int(0.006 * RATE))):
        t = (i - start) / RATE
        x = rng.uniform(-1, 1) * math.exp(-t / 0.0015)
        y = 0.75 * (prev_y + x - prev_x)
        prev_x, prev_y = x, y
        out[i] += gain * 1.4 * y
    return out


def build():
    rng = random.Random(7)
    n = int(LENGTH * RATE)
    main = strike(n, 0, 1.0, rng)
    rattle = strike(n, int(0.009 * RATE), 0.2, rng)  # kernel knocking the inside of the shell
    y = [a + b for a, b in zip(main, rattle)]
    # gentle one-pole low-pass (~9 kHz) so it sits in the mix and is not a digital tick
    k = math.exp(-2 * math.pi * 9000 / RATE)
    s = 0.0
    for i, x in enumerate(y):
        s = (1 - k) * x + k * s
        y[i] = s
    # 15 ms fade-out to silence
    fade = int(0.015 * RATE)
    for i in range(fade):
        y[n - fade + i] *= 1 - i / fade
    peak = max(abs(v) for v in y)
    scale = 10 ** (PEAK_DB / 20) / peak
    return [v * scale for v in y]


def main():
    y = build()
    pcm = array.array("h", (int(round(v * 32767)) for v in y))
    with wave.open(OUT, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(pcm.tobytes())
    peak_db = 20 * math.log10(max(abs(v) for v in pcm) / 32768)
    assert abs(peak_db - PEAK_DB) < 0.2, peak_db
    assert pcm[-1] == 0 and max(abs(v) for v in pcm[-20:]) < 50, "tail must end in silence"
    print(f"wrote {OUT}: {len(pcm) / RATE:.3f} s, peak {peak_db:.1f} dBFS")


if __name__ == "__main__":
    main()
