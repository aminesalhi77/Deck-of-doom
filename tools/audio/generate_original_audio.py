#!/usr/bin/env python3
"""Generate the game's original, license-safe music loops and sound effects.

Uses only Python's standard library. Run from the repository root:
    python3 tools/audio/generate_original_audio.py
"""

from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path
from typing import Callable, Iterable

ROOT = Path(__file__).resolve().parents[2]
MUSIC_DIR = ROOT / "assets" / "audio" / "music"
SFX_DIR = ROOT / "assets" / "audio" / "sfx"
SAMPLE_RATE = 22_050
TAU = math.tau


def midi(note: float) -> float:
    return 440.0 * (2.0 ** ((note - 69.0) / 12.0))


def pcm16(value: float) -> int:
    return max(-32768, min(32767, round(max(-1.0, min(1.0, value)) * 32767.0)))


def write_wave(path: Path, channels: int, frames: Iterable[tuple[float, ...]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as out:
        out.setnchannels(channels)
        out.setsampwidth(2)
        out.setframerate(SAMPLE_RATE)
        buffer = bytearray()
        for frame in frames:
            for sample in frame:
                buffer.extend(struct.pack("<h", pcm16(sample)))
        out.writeframes(buffer)


def envelope(t: float, duration: float, attack: float = 0.01, release: float = 0.08) -> float:
    if t < 0.0 or t >= duration:
        return 0.0
    a = min(1.0, t / max(attack, 1e-4))
    r = min(1.0, (duration - t) / max(release, 1e-4))
    return a * r


def bell(t: float, freq: float, length: float, amp: float = 0.1, decay: float = 4.0) -> float:
    if t < 0.0 or t >= length:
        return 0.0
    env = math.exp(-decay * t / length)
    return amp * env * (
        math.sin(TAU * freq * t)
        + 0.36 * math.sin(TAU * freq * 2.01 * t)
        + 0.14 * math.sin(TAU * freq * 3.97 * t)
    )


def music_loop(kind: str) -> Iterable[tuple[float, float]]:
    if kind == "wilds":
        bpm = 80.0
        pad_gain = 0.030
        bass_gain = 0.047
        pluck_gain = 0.040
        chords = [
            (50, (50, 57, 62, 64)),  # D minor add9
            (46, (46, 53, 57, 62)),  # Bb major 7
            (41, (41, 48, 53, 55)),  # F add2
            (48, (48, 55, 60, 62)),  # C sus2
        ]
        duration = 48.0
        seed = 71
    else:
        bpm = 84.0
        pad_gain = 0.033
        bass_gain = 0.066
        pluck_gain = 0.025
        chords = [
            (50, (50, 57, 62, 65)),
            (46, (46, 53, 58, 62)),
            (48, (48, 55, 60, 64)),
            (45, (45, 52, 57, 60)),
        ]
        duration = 45.714285714
        seed = 84

    rng = random.Random(seed)
    beat = 60.0 / bpm
    bar = beat * 4.0
    total = round(duration * SAMPLE_RATE)
    phases = [rng.random() * TAU for _ in range(4)]
    # Events occur on a stable beat grid so the loop rejoins without a click.
    for i in range(total):
        t = i / SAMPLE_RATE
        bar_index = int(t / bar) % len(chords)
        local_bar = t % bar
        root, notes = chords[bar_index]
        edge = min(1.0, local_bar / 0.55, (bar - local_bar) / 0.55)
        edge = max(0.0, edge)
        left = 0.0
        right = 0.0

        # A warm, slow-moving bowed pad with wide, gentle note spacing.
        for n, note in enumerate(notes):
            f = midi(note)
            phase = phases[n]
            slow_detune = 0.18 * math.sin(TAU * t / 13.0 + n)
            tone = math.sin(TAU * (f + slow_detune) * t + phase)
            overtone = math.sin(TAU * (f * 2.005) * t + phase * 0.6) * 0.17
            voice = (tone + overtone) * pad_gain * edge
            pan = (-0.42, -0.16, 0.16, 0.42)[n]
            left += voice * (0.78 - pan * 0.32)
            right += voice * (0.78 + pan * 0.32)

        # Soft root drone and low pulse; the battle version is a little firmer.
        root_freq = midi(root - 12)
        drone = math.sin(TAU * root_freq * t) * bass_gain
        drone += math.sin(TAU * root_freq * 0.5 * t) * bass_gain * 0.35
        left += drone
        right += drone * 0.96

        beat_index = int(t / beat)
        beat_phase = t - beat_index * beat
        if kind == "wilds":
            # A sparse struck-glass phrase every other beat, never a hard drum.
            if beat_index % 2 == 0:
                note = notes[(beat_index // 2 + bar_index) % len(notes)] + 12
                pluck = bell(beat_phase, midi(note), beat * 0.86, pluck_gain, 5.5)
                left += pluck * 0.82
                right += pluck * 1.08
            # Quiet air-like motion, keyed to the loop for a seamless end/start.
            air = math.sin(TAU * 0.083 * t + 0.4) * math.sin(TAU * 0.17 * t + 1.2)
            left += air * 0.006
            right -= air * 0.005
        else:
            # Tense heartbeat on alternating beats with a lightly muted tick.
            if beat_index % 4 in (0, 2):
                kick_env = math.exp(-12.0 * beat_phase / beat)
                kick_freq = 58.0 + 26.0 * math.exp(-22.0 * beat_phase)
                kick = math.sin(TAU * kick_freq * beat_phase) * kick_env * 0.075
                left += kick
                right += kick
            if beat_index % 4 == 3:
                tick_env = math.exp(-18.0 * beat_phase / beat)
                tick = math.sin(TAU * 1800.0 * beat_phase) * tick_env * 0.012
                left += tick
                right += tick * 0.8
            if beat_index % 2 == 1:
                note = notes[(beat_index // 2) % len(notes)] + 12
                pluck = bell(beat_phase, midi(note), beat * 0.45, pluck_gain, 7.0)
                left += pluck
                right += pluck * 0.8

        # Tiny deterministic stereo drift, avoiding a static hard-panned image.
        width = 0.018 * math.sin(TAU * t / 19.0)
        peak = 0.37 if kind == "wilds" else 0.43
        seam = min(1.0, t / 0.24, (duration - t) / 0.24)
        seam = seam * seam * (3.0 - 2.0 * seam)
        yield (max(-peak, min(peak, left * (1.0 + width) * seam)),
               max(-peak, min(peak, right * (1.0 - width) * seam)))


def write_sfx(name: str, duration: float, render: Callable[[float], float]) -> None:
    count = round(duration * SAMPLE_RATE)
    def frames() -> Iterable[tuple[float]]:
        for i in range(count):
            t = i / SAMPLE_RATE
            yield (render(t),)
    write_wave(SFX_DIR / f"{name}.wav", 1, frames())


def make_sfx() -> None:
    rng = random.Random(1337)

    def click(t: float) -> float:
        d = 0.13
        env = envelope(t, d, 0.001, 0.07)
        freq = 760.0 - 170.0 * min(t / d, 1.0)
        transient = (rng.random() * 2.0 - 1.0) * math.exp(-t * 120.0) * 0.12
        return transient + env * (math.sin(TAU * freq * t) * 0.16 + math.sin(TAU * freq * 1.51 * t) * 0.035)

    def select(t: float) -> float:
        return bell(t, 920.0, 0.34, 0.18, 3.8) + bell(t - 0.035, 1380.0, 0.25, 0.07, 4.8)

    def deselect(t: float) -> float:
        return bell(t, 520.0, 0.24, 0.13, 5.5) + bell(t - 0.025, 390.0, 0.25, 0.045, 6.0)

    def melee(t: float) -> float:
        d = 0.42
        noise = (rng.random() * 2.0 - 1.0) * math.exp(-t * 25.0) * 0.22
        thump = math.sin(TAU * (88.0 - 32.0 * min(t / d, 1.0)) * t) * math.exp(-t * 12.0) * 0.30
        metal = math.sin(TAU * 690.0 * t) * math.exp(-t * 18.0) * 0.07
        return (noise + thump + metal) * envelope(t, d, 0.001, 0.25)

    def ranged(t: float) -> float:
        d = 0.45
        whoosh_env = min(1.0, t / 0.07) * math.exp(-max(0.0, t - 0.07) * 8.0)
        whoosh = (rng.random() * 2.0 - 1.0) * whoosh_env * 0.10
        zap = math.sin(TAU * (980.0 - 400.0 * t / d) * t) * math.exp(-t * 7.0) * 0.10
        impact = math.sin(TAU * 74.0 * t) * math.exp(-max(0.0, t - 0.22) * 28.0) * 0.20
        return whoosh + zap + impact

    def fire(t: float) -> float:
        d = 0.52
        swell = math.sin(min(1.0, t / d) * math.pi * 0.5)
        noise = (rng.random() * 2.0 - 1.0) * math.exp(-t * 4.3) * 0.14
        roar = math.sin(TAU * (105.0 + 34.0 * math.sin(TAU * 7.0 * t)) * t) * 0.14
        crackle = (rng.random() * 2.0 - 1.0) * math.exp(-t * 15.0) * 0.07
        return (noise + roar + crackle) * swell * envelope(t, d, 0.012, 0.22)

    def frost(t: float) -> float:
        return bell(t, 1680.0, 0.64, 0.11, 2.8) + bell(t - 0.045, 1120.0, 0.56, 0.08, 3.2) + bell(t - 0.11, 2160.0, 0.38, 0.045, 4.0)

    def poison(t: float) -> float:
        d = 0.56
        env = envelope(t, d, 0.03, 0.24)
        wobble = 1.0 + 0.12 * math.sin(TAU * 8.0 * t)
        bubble = math.sin(TAU * (185.0 + 52.0 * math.sin(TAU * 3.2 * t)) * t) * 0.19
        fizz = (rng.random() * 2.0 - 1.0) * math.exp(-t * 7.0) * 0.05
        return (bubble * wobble + fizz) * env

    def lightning(t: float) -> float:
        d = 0.36
        env = math.exp(-t * 17.0)
        crack = (rng.random() * 2.0 - 1.0) * env * 0.2
        tone = math.sin(TAU * (1750.0 - 250.0 * t / d) * t) * env * 0.16
        pulse = 0.0
        for delay in (0.0, 0.055, 0.13):
            local = t - delay
            if local >= 0.0:
                pulse += math.sin(TAU * 420.0 * local) * math.exp(-local * 36.0) * 0.08
        return crack + tone + pulse

    def summon(t: float) -> float:
        d = 1.05
        rise = min(1.0, t / 0.55)
        env = envelope(t, d, 0.08, 0.45)
        freq = 360.0 + 680.0 * rise
        shimmer = math.sin(TAU * freq * t) * 0.11
        overtone = math.sin(TAU * freq * 1.502 * t) * 0.035
        airy = (rng.random() * 2.0 - 1.0) * math.exp(-t * 3.5) * 0.025
        return (shimmer + overtone + airy) * env

    def battle_start(t: float) -> float:
        d = 0.82
        env = envelope(t, d, 0.025, 0.42)
        sweep = math.sin(TAU * (94.0 + 58.0 * min(t / d, 1.0)) * t) * 0.12
        brass = math.sin(TAU * 196.0 * t) * 0.085 + math.sin(TAU * 293.66 * t) * 0.035
        shimmer = math.sin(TAU * 880.0 * t) * math.exp(-t * 5.5) * 0.035
        return (sweep + brass + shimmer) * env

    def reward(t: float) -> float:
        return (bell(t, 1318.5, 0.46, 0.12, 4.2)
                + bell(t - 0.09, 1760.0, 0.48, 0.10, 4.7)
                + bell(t - 0.18, 2217.5, 0.52, 0.085, 5.2))

    def relic(t: float) -> float:
        return (bell(t, 784.0, 0.95, 0.12, 2.8)
                + bell(t - 0.08, 1174.7, 0.82, 0.095, 3.1)
                + bell(t - 0.18, 1568.0, 0.70, 0.07, 3.4)
                + bell(t - 0.32, 2349.3, 0.58, 0.04, 4.0))

    def victory(t: float) -> float:
        return (bell(t, 523.25, 0.9, 0.10, 3.0)
                + bell(t - 0.18, 659.25, 0.86, 0.09, 3.2)
                + bell(t - 0.36, 783.99, 0.82, 0.085, 3.5)
                + bell(t - 0.54, 1046.5, 0.68, 0.06, 4.0))

    def defeat(t: float) -> float:
        d = 1.05
        env = envelope(t, d, 0.02, 0.45)
        fade = max(0.0, 1.0 - t / d)
        chord = (math.sin(TAU * 146.83 * t) + 0.55 * math.sin(TAU * 110.0 * t)
                 + 0.24 * math.sin(TAU * 73.42 * t))
        return chord * env * fade * 0.10

    sounds = {
        "ui_click": (0.14, click),
        "card_select": (0.36, select),
        "card_deselect": (0.27, deselect),
        "attack_melee": (0.44, melee),
        "attack_ranged": (0.46, ranged),
        "attack_fire": (0.54, fire),
        "attack_frost": (0.66, frost),
        "attack_poison": (0.58, poison),
        "attack_lightning": (0.40, lightning),
        "summon_reveal": (1.08, summon),
        "battle_start": (0.84, battle_start),
        "coin_reward": (0.72, reward),
        "relic_reward": (1.06, relic),
        "battle_victory": (1.15, victory),
        "battle_defeat": (1.08, defeat),
    }
    for name, (duration, render) in sounds.items():
        write_sfx(name, duration, render)
        print(f"Wrote {SFX_DIR / (name + '.wav')}")


def main() -> None:
    write_wave(MUSIC_DIR / "wilds_ambient.wav", 2, music_loop("wilds"))
    print(f"Wrote {MUSIC_DIR / 'wilds_ambient.wav'}")
    write_wave(MUSIC_DIR / "battle_pulse.wav", 2, music_loop("battle"))
    print(f"Wrote {MUSIC_DIR / 'battle_pulse.wav'}")
    make_sfx()


if __name__ == "__main__":
    main()
