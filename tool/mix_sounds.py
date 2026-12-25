#!/usr/bin/env python3
"""Lays the game's own sounds under a clip.

    tool/mix_sounds.py <clip.sounds> <seconds> <out.wav>

The .sounds file is what tool/store_film.dart overheard while filming: a line
for each sound, the frame it was asked for at and its file under assets/.
"""
import array
import math
import sys
import wave

RATE = 44100
FPS = 30
PEAK = 0.8  # of full scale, about -2 dB


def load(path):
    """The samples of a 16-bit mono file, from -1 to 1, at RATE."""
    with wave.open(path) as f:
        assert (f.getsampwidth(), f.getnchannels()) == (2, 1), path
        raw = array.array("h", f.readframes(f.getnframes()))
        step = f.getframerate() / RATE
    out = []
    for i in range(int((len(raw) - 1) / step)):
        at = i * step
        n = int(at)
        out.append((raw[n] + (raw[n + 1] - raw[n]) * (at - n)) / 32768)
    return out


def main():
    source, seconds, target = sys.argv[1:]
    mix = [0.0] * round(float(seconds) * RATE)
    files = {}
    for line in open(source, encoding="utf-8"):
        frame, path = line.split()
        if path not in files:
            files[path] = load(path)
        start = int(frame) * RATE // FPS
        for i, value in enumerate(files[path][: max(0, len(mix) - start)]):
            mix[start + i] += value
    # Notes that ring over each other are pressed down gently, not cut off.
    mix = [math.tanh(v) for v in mix]
    gain = PEAK / (max(map(abs, mix)) or 1) * 32767
    # The last tenth of a second fades, so that no note ends in a click.
    fade = RATE // 10
    for i in range(1, fade + 1):
        mix[-i] *= i / fade
    both = array.array("h")
    for v in mix:
        both.extend((round(v * gain),) * 2)
    with wave.open(target, "wb") as f:
        f.setparams((2, 2, RATE, 0, "NONE", None))
        f.writeframes(both.tobytes())


main()
