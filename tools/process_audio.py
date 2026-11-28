"""Turns picked ElevenLabs takes into game-ready files.

Run from the repo root: py -3 tools/process_audio.py [tools/audio_picks_p2.json]
Reads assets/audio/takes/<id>_<n>.mp3, writes assets/audio/sfx/<id>.ogg (variants <id>_2.ogg, ...)
or, for kind "music", copies the mp3 to assets/audio/music/<id>.mp3 unchanged.

oneshot: optional pitch shift / cut, trim leading silence (keep 5 ms) and trailing silence
         (keep 50 ms), 20 ms fade-out, peak -3 dBFS.
loop:    optional cut, no trim, 5 ms edge fades only when cut, peak -6 dBFS.
amb:     no trim, peak -12 dBFS (beds sit under the music).
Ends with a self-check that every output exists and hits its peak target.
"""
import json
import shutil
import sys
from pathlib import Path

import librosa
import numpy as np
import soundfile as sf

TAKES = Path("assets/audio/takes")
SFX = Path("assets/audio/sfx")
MUSIC = Path("assets/audio/music")
PEAK_DB = {"oneshot": -3.0, "loop": -6.0, "amb": -12.0}


def db(x):
    return 20 * np.log10(max(x, 1e-9))


def process(y, sr, kind, opt):
    """y: (channels, samples) float."""
    if opt.get("pitch"):
        y = np.stack([librosa.effects.pitch_shift(c, sr=sr, n_steps=opt["pitch"]) for c in y])
    if opt.get("cut_end"):
        y = y[:, : int(opt["cut_end"] * sr)]
    env = np.abs(y).max(axis=0)
    if kind == "oneshot":
        loud = np.where(env > env.max() * 10 ** (-40 / 20))[0]
        start = max(0, loud[0] - int(0.005 * sr))
        tail = np.where(env > env.max() * 10 ** (-50 / 20))[0][-1]
        end = min(y.shape[1], tail + int(0.05 * sr))
        y = y[:, start:end]
        fade = int(opt.get("fade_out", 0.02) * sr)
        y[:, -fade:] *= np.linspace(1, 0, fade)
    elif opt.get("cut_end"):
        edge = int(0.005 * sr)
        y[:, :edge] *= np.linspace(0, 1, edge)
        y[:, -edge:] *= np.linspace(1, 0, edge)
    return y * (10 ** (PEAK_DB[kind] / 20) / np.abs(y).max())


def main():
    picks = json.loads(Path(sys.argv[1] if len(sys.argv) > 1 else "tools/audio_picks_p2.json").read_text())
    written = []
    for sid, p in picks.items():
        if sid.startswith("_"):
            continue
        for i, take in enumerate(p["takes"]):
            src = TAKES / f"{sid}_{take}.mp3"
            name = sid if i == 0 else f"{sid}_{i + 1}"
            if p["kind"] == "music":
                dst = MUSIC / f"{name}.mp3"
                shutil.copyfile(src, dst)
                written.append((dst, None))
                continue
            y, sr = librosa.load(src, sr=None, mono=False)
            y = np.atleast_2d(y)
            out = process(y, sr, p["kind"], p)
            dst = SFX / f"{name}.ogg"
            # chunked: one big Vorbis write overflows libsndfile's stack on Windows
            with sf.SoundFile(dst, "w", sr, out.shape[0], format="OGG", subtype="VORBIS") as f:
                for s in range(0, out.shape[1], 8192):
                    f.write(out[:, s:s + 8192].T)
            written.append((dst, PEAK_DB[p["kind"]]))
            print(f"{dst.name:30s} {out.shape[1] / sr:5.2f}s  from take {take}")
    # self-check: every file exists and decodes; peaks within 3 dB of target (Vorbis moves the
    # peak of noisy sounds by 1-2 dB). Files off by more than 1 dB are listed.
    off = []
    for dst, target in written:
        assert dst.exists() and dst.stat().st_size > 0, dst
        if target is not None:
            y, _ = sf.read(dst)
            err = db(np.abs(y).max()) - target
            if abs(err) > 1.0:
                off.append(f"{dst.name} {err:+.1f} dB")
            assert abs(err) < 3.0, (dst, err)
    print(f"ok: {len(written)} files" + (f"; peak off by >1 dB: {', '.join(off)}" if off else ""))


if __name__ == "__main__":
    main()
