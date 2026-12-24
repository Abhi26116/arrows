#!/usr/bin/env python3
"""Makes the sound styles in assets/sounds/<style>/.

    python3 tool/sounds.py            every style
    python3 tool/sounds.py sitar      only these

Every sound is worked out here from sine waves and noise, so there is no
recording and no licence behind any of them. Needs numpy. The same input gives
the same files.

A style is an instrument: a function that plays one note. The files are the
same for all of them: pop1 to pop8 go up the scale of a streak, and tap, hint,
star, win and blocked are short phrases on the same instrument. The classic
style is older and lies directly in assets/sounds/.
"""

import os
import sys
import wave

import numpy as np

RATE = 24000
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sounds')

C, D, E, G, A = 261.63, 293.66, 329.63, 392.00, 440.00
# The scale of the classic style: C D E G A, and round again.
SCALE = [C, D, E, G, A, C * 2, D * 2, E * 2]


def seconds(length):
    return np.arange(int(length * RATE)) / RATE


def noise(count, seed=1):
    return np.random.default_rng(seed).uniform(-1, 1, count)


def ring(t, freq, level, half):
    """A sine that loses half its strength every [half] seconds."""
    if freq > RATE * 0.46:
        return np.zeros_like(t)
    return level * np.sin(2 * np.pi * freq * t) * 0.5 ** (t / half)


def attack(sound, length):
    """Starts [sound] over [length] seconds, and lets it end without a click."""
    n = max(1, int(length * RATE))
    sound = sound.copy()
    sound[:n] *= 0.5 - 0.5 * np.cos(np.pi * np.arange(n) / n)
    n = len(sound) // 4
    sound[-n:] *= 0.5 + 0.5 * np.cos(np.pi * np.arange(n) / n)
    return sound


def low_pass(sound, cutoff):
    """Takes away what is above [cutoff], gently."""
    spectrum = np.fft.rfft(sound, 2 * len(sound))
    freq = np.fft.rfftfreq(2 * len(sound), 1 / RATE)
    return np.fft.irfft(spectrum / np.sqrt(1 + (freq / cutoff) ** 4))[: len(sound)]


def room(sound, size, wet, seed=7):
    """The sound in a room: an echo of fading noise, [size] seconds long."""
    t = seconds(size)
    echo = low_pass(noise(len(t), seed) * 0.5 ** (t / (size / 5)), 5000)
    echo[: int(0.008 * RATE)] = 0
    echo /= np.sqrt(np.sum(echo**2))
    n = len(sound) + len(echo)
    tail = np.fft.irfft(np.fft.rfft(sound, n) * np.fft.rfft(echo, n), n)
    dry = np.zeros(n)
    dry[: len(sound)] = sound
    return dry + wet * tail


# —— Instruments: freq is the note as written in SCALE, middle C upwards ——


# Several play higher than written: a phone's speaker has little below 350 Hz.


def marimba(freq, length=0.5):
    f, t = freq * 1.5, seconds(length)
    bar = (
        ring(t, f, 1, 0.075)
        + ring(t, f * 3.93, 0.32, 0.022)
        + ring(t, f * 9.2, 0.10, 0.008)
    )
    mallet = low_pass(noise(len(t)) * 0.5 ** (t / 0.003), 1800) * 0.5
    return room(attack(bar + mallet, 0.0015), 0.25, 0.16)


def bubbles(freq, length=0.24):
    f, t = freq * 1.5, seconds(length)
    # A bubble sings higher as it shrinks.
    sweep = f * (1 + 0.95 * (1 - np.exp(-t / 0.045)))
    drop = np.sin(2 * np.pi * np.cumsum(sweep) / RATE) * 0.5 ** (t / 0.035)
    late = np.zeros_like(t)
    n = int(0.055 * RATE)
    late[n:] = drop[:-n] * 0.32
    return room(attack(drop + late, 0.006), 0.18, 0.12)


def arcade(freq, length=0.26):
    t = seconds(length)

    def square(f, t):
        wave_ = np.zeros_like(t)
        n = 1
        while f * n < 8000:
            # A pulse that is up a quarter of the time.
            wave_ += np.sin(np.pi * n / 4) / n * np.cos(2 * np.pi * f * n * t)
            n += 1
        return wave_

    step = 0.055
    first, second = square(freq * 2, t), square(freq * 3, t)
    mix = np.where(t < step, first, second * 0.5 ** ((t - step) / 0.055))
    return attack(low_pass(mix, 7500), 0.002)


def musicbox(freq, length=1.0):
    f, t = freq * 4, seconds(length)
    comb = (
        ring(t, f, 1, 0.16)
        + ring(t, f * 1.0025, 0.35, 0.2)
        + ring(t, f * 2.01, 0.16, 0.07)
        + ring(t, f * 5.4, 0.10, 0.02)
        + ring(t, f / 2, 0.14, 0.09)
    )
    pluck = noise(len(t)) * 0.5 ** (t / 0.0012) * 0.12
    return room(attack(comb + pluck, 0.001), 0.6, 0.22)


def piano(freq, length=1.0):
    f, t = freq * 1.5, seconds(length)
    sound = np.zeros_like(t)
    for n in range(1, 22):
        partial = f * n * np.sqrt(1 + 0.0004 * n * n)
        level = 1 / n**1.15 * (0.35 + 0.65 * abs(np.sin(np.pi * n / 7.3)))
        half = 0.34 / (1 + 0.32 * n) * (C / f) ** 0.4 * 1.4
        # Two strings a hair apart, as in the real thing.
        sound += ring(t, partial, level, half) + ring(t, partial * 1.0009, level * 0.6, half * 1.3)
    hammer = low_pass(noise(len(t)) * 0.5 ** (t / 0.006), 900) * 0.5
    return room(attack(sound + hammer, 0.002), 0.7, 0.16)


def crystal(freq, length=1.1):
    f, t = freq * 2, seconds(length)
    glass = (
        ring(t, f, 1, 0.22)
        + ring(t, f * 1.004, 0.55, 0.26)
        + ring(t, f * 2.32, 0.26, 0.10)
        + ring(t, f * 4.25, 0.24, 0.07)
        + ring(t, f * 6.63, 0.12, 0.035)
    )
    return room(attack(glass, 0.004), 0.9, 0.38)


def sitar(freq, length=1.05):
    up = 4 / 3
    f, t = freq * up, seconds(length)
    # The pull on the string: a little sharp, and down onto the note.
    bend = 1 + 0.018 * np.exp(-t / 0.035)
    phase = 2 * np.pi * np.cumsum(f * bend) / RATE
    sound = np.zeros_like(t)
    # The curved bridge is what makes it buzz: the overtones do not fade in
    # turn, a bright band runs down through them while the string rings.
    band = 5 + 15 * np.exp(-t / 0.16)
    for n in range(1, 40):
        if f * n > RATE * 0.45:
            break
        buzz = np.exp(-(((n - band) / 5) ** 2))
        sound += np.sin(phase * n + n * n * 0.4) * (
            0.75 / n**1.1 * 0.5 ** (t / (0.30 / (1 + 0.07 * n)))
            + 0.17 * buzz * 0.5 ** (t / 0.17)
        )
    # Strings nobody touches, humming along on Sa and Pa.
    hum = attack(ring(t, C * up, 0.10, 0.4) + ring(t, G * up, 0.08, 0.4), 0.06)
    nail = noise(len(t)) * 0.5 ** (t / 0.002) * 0.25
    return room(attack(sound + hum + nail, 0.0015), 0.5, 0.14)


def space(freq, length=0.62):
    f, t = freq * 2, seconds(length)
    fall = f * (1 + 1.6 * np.exp(-t / 0.028))
    phase = 2 * np.pi * np.cumsum(fall) / RATE
    # One wave bends another: the glassy buzz of old synthesizers.
    depth = 2.6 * np.exp(-t / 0.07)
    tone = np.sin(phase + depth * np.sin(phase * 1.5)) * 0.5 ** (t / 0.07)
    under = np.sin(phase / 2) * 0.35 * 0.5 ** (t / 0.09)
    sound = attack(tone + under, 0.003)
    for i, level in ((1, 0.34), (2, 0.14)):
        n = int(0.13 * i * RATE)
        sound[n:] += (tone * level)[:-n]
    return room(sound, 0.7, 0.2)


STYLES = {
    f.__name__: f
    for f in (marimba, bubbles, arcade, musicbox, piano, crystal, sitar, space)
}


# —— Phrases ——


def phrase(play, notes):
    """Notes as (when, freq, level), laid over each other."""
    parts = [(int(at * RATE), play(freq) * level) for at, freq, level in notes]
    out = np.zeros(max(at + len(p) for at, p in parts))
    for at, part in parts:
        out[at : at + len(part)] += part
    return out


def loudness(sound):
    """The loudest twentieth of a second, heard roughly as an ear does."""
    spectrum = np.fft.rfft(sound)
    freq = np.fft.rfftfreq(len(sound), 1 / RATE)
    # A-weighting without its fixed gain.
    f2 = freq**2
    weight = (12194**2 * f2**2) / (
        (f2 + 20.6**2)
        * np.sqrt((f2 + 107.7**2) * (f2 + 737.9**2))
        * (f2 + 12194**2)
    )
    heard = np.fft.irfft(spectrum * weight * 1.26, len(sound))
    n = int(0.05 * RATE)
    power = np.convolve(heard**2, np.ones(n) / n, 'same')
    return np.sqrt(power.max())


def save(style, name, sound, target, longest):
    """Writes [sound] as loud as [target] says, at most [longest] seconds of it
    and without its silent end."""
    sound = sound[: int(longest * RATE)].copy()
    out = int(len(sound) * 0.35)
    sound[-out:] *= 0.5 + 0.5 * np.cos(np.pi * np.arange(out) / out)
    sound = sound - sound.mean()
    gain = min(target / loudness(sound), 0.85 / abs(sound).max())
    sound = sound * gain
    last = np.nonzero(abs(sound) > 0.002)[0][-1] + 1
    sound = sound[:last]
    fade = min(len(sound), int(0.02 * RATE))
    sound[-fade:] *= np.linspace(1, 0, fade)
    folder = os.path.join(OUT, style)
    os.makedirs(folder, exist_ok=True)
    with wave.open(os.path.join(folder, name + '.wav'), 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((sound * 32767).round().astype('<i2').tobytes())
    return len(sound) / RATE


def make(style):
    play = STYLES[style]
    for i, freq in enumerate(SCALE):
        save(style, f'pop{i + 1}', play(freq), 0.26, 0.8)
    save(style, 'tap', play(E), 0.06, 0.12)
    save(style, 'blocked', phrase(play, [(0, C / 2, 1), (0.012, C / 2 * 1.06, 0.9)]), 0.12, 0.34)
    save(style, 'hint', phrase(play, [(0, G, 0.8), (0.1, C * 2, 1)]), 0.13, 0.8)
    rise = [(0, E, 0.7), (0.06, G, 0.8), (0.12, C * 2, 0.9), (0.18, E * 2, 1)]
    save(style, 'star', phrase(play, rise), 0.24, 1.0)
    save(
        style,
        'win',
        phrase(
            play,
            [(0, C, 0.8), (0.11, E, 0.8), (0.22, G, 0.85), (0.33, C * 2, 0.9)]
            + [(0.5, C, 0.6), (0.5, G, 0.6), (0.5, C * 2, 0.7), (0.5, E * 2, 0.8)],
        ),
        0.22,
        1.5,
    )


if __name__ == '__main__':
    for style in sys.argv[1:] or STYLES:
        make(style)
        print(style)
