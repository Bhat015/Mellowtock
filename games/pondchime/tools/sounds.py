"""Render Pondchime's ten original single-shot sounds using Python 3.9+."""

import argparse
import math
from array import array
from pathlib import Path
import sys
import wave

OUT = Path(__file__).resolve().parents[1] / "assets" / "sounds"
RATE = 44100
NOTES = (62, 64, 66, 69, 71, 74, 76, 78)  # D major pentatonic, D4 through F#5
TAU = math.tau


def length(seconds):
    return round(seconds * RATE)


def rise(x):
    return 0.5 - 0.5 * math.cos(math.pi * min(x, 1.0))


def chime(track, start, midi, gain=1.0, bass=False):
    """A plucked body with a short rising water sound at the tip."""
    offset = length(start)
    freq = 440 * 2 ** ((midi - 69) / 12)
    sustain = 0.195 if bass else 0.135
    for i in range(len(track) - offset):
        t = i / RATE
        # Integrate a small pitch drop so the attack settles without a jump.
        phase = TAU * freq * (t + 0.00022 * (1 - math.exp(-t / 0.012)))
        body = math.sin(phase)
        # Extra overtones help the lower notes speak on a small speaker.
        octave = 0.62 if bass else 0.30
        body += octave * math.sin(phase * 2.001) * math.exp(-5 * t)
        body += 0.22 * math.sin(phase * 3.002) * math.exp(-12 * t)
        body += 0.09 * math.sin(phase * 4.016) * math.exp(-23 * t)
        # A soft, quick upward chirp, distinct from the sustained pitch.
        drop = TAU * freq * (2.8 * t - 0.021 * (1 - math.exp(-t / 0.016)))
        body += 0.23 * math.sin(drop) * math.exp(-35 * t)
        track[offset + i] += gain * rise(t / 0.005) * math.exp(-t / sustain) * body


def render(name):
    if name == "bloom":
        track = [0.0] * length(1.20)
        for at, midi, level in [(0, 69, 0.64), (0.10, 71, 0.56), (0.26, 78, 0.53),
                                (0.48, 74, 0.88), (0.48, 62, 0.48)]:
            chime(track, at, midi, level)
        peak = 0.23
    elif name == "bass":
        track = [0.0] * length(0.85)
        chime(track, 0, 50, bass=True)
        peak = 0.18
    else:
        track = [0.0] * length(0.64)
        chime(track, 0, NOTES[int(name)])
        peak = 0.22

    # Two quiet early reflections. Fade both the body and reflections together.
    mixed = track.copy()
    for at, level in [(0.041, 0.10), (0.079, 0.055)]:
        delay = length(at)
        for i in range(delay, len(track)):
            mixed[i] += level * track[i - delay]
    fade = length(0.09)
    for i in range(fade):
        mixed[-1 - i] *= rise(i / fade)
    scale = peak * 32767 / max(map(abs, mixed))
    pcm = array("h", (round(s * scale) for s in mixed))
    if sys.byteorder != "little":
        pcm.byteswap()
    return pcm.tobytes()


def verify(path, expected):
    with wave.open(str(path), "rb") as source:
        if (source.getnchannels(), source.getsampwidth(), source.getframerate(),
                source.getcomptype()) != (1, 2, RATE, "NONE"):
            raise ValueError(f"{path}: expected mono signed 16-bit PCM at {RATE} Hz")
        data = source.readframes(source.getnframes())
    if data != expected:
        raise ValueError(f"{path}: samples differ from the generator")
    samples = array("h", data)
    if sys.byteorder != "little":
        samples.byteswap()
    peak = max(map(abs, samples)) / 32768
    if not 0.15 <= peak < 0.24:
        raise ValueError(f"{path}: expected a clear signal with mixing headroom")
    if samples[0] or samples[-1] or max(map(abs, samples[-length(0.005):])) > 5:
        raise ValueError(f"{path}: expected quiet endpoints and a faded tail")
    print(f"{path.name:10} {len(samples) / RATE:.3f} s  {20 * math.log10(peak):.2f} dBFS")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="verify without writing")
    args = parser.parse_args()
    total = 0
    for name in [str(i) for i in range(len(NOTES))] + ["bass", "bloom"]:
        pcm = render(name)
        path = OUT / f"{name}.wav"
        if not args.check:
            OUT.mkdir(parents=True, exist_ok=True)
            with wave.open(str(path), "wb") as sink:
                sink.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
                sink.writeframes(pcm)
        verify(path, pcm)
        total += path.stat().st_size
    if total > 700_000:
        raise ValueError("Sound set exceeds 700,000 bytes")
    print(f"10 sounds, {total:,} bytes")


if __name__ == "__main__":
    main()
