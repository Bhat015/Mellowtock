"""Generate Tidy Tuck's original sounds and music. Standard library only.

No third-party samples: every sound is synthesised here, so the audio is ours
to ship. Run from games/tidy_tuck:  python3 tools/generate_audio.py
"""
import math
import random
import struct
import wave
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / 'assets' / 'audio'
RATE = 22050


def buffer(seconds):
    return [0.0] * int(seconds * RATE)


def add_tone(buf, start, freq, length, amp, decay=6.0, attack=0.004, harmonics=((1, 1.0),), glide=0.0, wrap=False):
    """Adds a decaying tone. `glide` bends the pitch by that ratio over the note."""
    n0 = int(start * RATE)
    n = int(length * RATE)
    phase = [0.0] * len(harmonics)
    for i in range(n):
        t = i / RATE
        env = min(1.0, t / attack) * math.exp(-t * decay / length)
        f = freq * (1 + glide * (i / n))
        v = 0.0
        for k, (mult, a) in enumerate(harmonics):
            phase[k] += 2 * math.pi * f * mult / RATE
            # Higher partials die away faster, like a struck bar.
            v += a * math.sin(phase[k]) * math.exp(-t * (mult - 1) * 9)
        j = n0 + i
        if wrap:
            j %= len(buf)
        elif j >= len(buf):
            break
        buf[j] += amp * env * v


def add_noise(buf, start, length, amp, decay=10.0, smooth=0.6, seed=1):
    """A soft, filtered noise burst (felt, wood, a swoosh)."""
    rng = random.Random(seed)
    n0 = int(start * RATE)
    n = int(length * RATE)
    last = 0.0
    for i in range(n):
        t = i / RATE
        env = min(1.0, t / 0.002) * math.exp(-t * decay / length)
        last = last * smooth + (rng.random() * 2 - 1) * (1 - smooth)
        j = n0 + i
        if j < len(buf):
            buf[j] += amp * env * last


def write(name, buf, gain=1.0):
    peak = max(1e-9, max(abs(v) for v in buf))
    scale = min(1.0, 0.92 / peak) * gain
    with wave.open(str(OUT / f'{name}.wav'), 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, v * scale)) * 30000)) for v in buf))


WOOD = ((1, 1.0), (2.76, 0.35), (5.4, 0.12))
MARIMBA = ((1, 1.0), (4, 0.28), (10, 0.06))
BELL = ((1, 1.0), (2.0, 0.4), (3.01, 0.18), (4.2, 0.08))


def sfx():
    b = buffer(0.12)
    add_tone(b, 0, 520, 0.09, 0.6, decay=5, harmonics=((1, 1), (2, 0.2)), glide=0.45)
    add_noise(b, 0, 0.04, 0.12, seed=2)
    write('pick', b)

    b = buffer(0.12)
    add_tone(b, 0, 1180, 0.07, 0.5, decay=7, harmonics=WOOD)
    add_noise(b, 0, 0.03, 0.35, smooth=0.3, seed=3)
    write('drop_s', b)

    b = buffer(0.2)
    add_tone(b, 0, 430, 0.15, 0.7, decay=7, harmonics=WOOD, glide=-0.08)
    add_noise(b, 0, 0.05, 0.45, smooth=0.5, seed=4)
    write('drop_m', b)

    b = buffer(0.26)
    add_tone(b, 0, 250, 0.22, 0.8, decay=7, harmonics=WOOD, glide=-0.1)
    add_tone(b, 0, 125, 0.18, 0.35, decay=6)
    add_noise(b, 0, 0.07, 0.5, smooth=0.7, seed=5)
    write('drop_l', b)

    b = buffer(0.16)
    add_noise(b, 0, 0.11, 0.5, decay=4, smooth=0.85, seed=6)
    add_tone(b, 0.07, 980, 0.06, 0.35, decay=6, harmonics=WOOD)
    write('turn', b)

    b = buffer(0.22)
    add_noise(b, 0, 0.18, 0.45, decay=4, smooth=0.9, seed=7)
    add_tone(b, 0, 640, 0.17, 0.3, decay=5, glide=-0.45)
    write('back', b)

    b = buffer(0.24)
    add_tone(b, 0, 330, 0.1, 0.5, decay=5, harmonics=((1, 1), (2, 0.25)))
    add_tone(b, 0.1, 262, 0.12, 0.5, decay=5, harmonics=((1, 1), (2, 0.25)))
    write('nope', b)

    b = buffer(0.6)
    for i, f in enumerate([1318.5, 1568.0, 2093.0, 2637.0]):
        add_tone(b, i * 0.06, f, 0.35, 0.32, decay=5, harmonics=BELL)
    write('hint', b)

    b = buffer(1.2)
    for i, f in enumerate([1046.5, 1318.5, 1568.0]):
        add_tone(b, i * 0.11, f, 0.8, 0.45, decay=5, harmonics=MARIMBA)
    add_tone(b, 0.33, 2093.0, 0.8, 0.2, decay=5, harmonics=BELL)
    write('chime', b)

    b = buffer(0.42)
    add_tone(b, 0, 150, 0.35, 0.9, decay=6, harmonics=WOOD, glide=-0.06)
    add_tone(b, 0, 300, 0.2, 0.3, decay=7, harmonics=WOOD)
    add_noise(b, 0, 0.09, 0.6, smooth=0.75, seed=8)
    write('lid', b)

    b = buffer(0.8)
    for i, f in enumerate([1568.0, 2093.0, 2637.0, 3136.0]):
        add_tone(b, i * 0.05, f, 0.5, 0.3, decay=5, harmonics=BELL)
    write('star', b)

    b = buffer(0.06)
    add_tone(b, 0, 920, 0.04, 0.5, decay=7, harmonics=WOOD)
    write('tap', b)

    b = buffer(0.4)
    add_tone(b, 0, 880, 0.25, 0.4, decay=5, harmonics=MARIMBA)
    add_tone(b, 0.09, 1174.7, 0.28, 0.4, decay=5, harmonics=MARIMBA)
    write('pair', b)


def midi(n):
    return 440 * 2 ** ((n - 69) / 12)


def music():
    """A calm 32-second marimba loop in F major. Tails wrap round to the start,
    so the loop has no seam."""
    bpm = 90
    beat = 60 / bpm
    bars = 12
    loop = bars * 4 * beat
    buf = buffer(loop)
    chords = [
        (53, [65, 69, 72]), (50, [62, 65, 69]), (46, [58, 62, 65]), (48, [60, 64, 67]),
        (53, [65, 69, 72]), (45, [57, 60, 64]), (46, [58, 62, 65]), (48, [60, 64, 67]),
        (50, [62, 65, 69]), (46, [58, 62, 65]), (53, [65, 69, 72]), (48, [60, 64, 67]),
    ]
    scale = [65, 67, 69, 72, 74, 77, 79, 81]  # F pentatonic-ish, upper register
    rng = random.Random(20261210)
    for bar, (root, triad) in enumerate(chords):
        t0 = bar * 4 * beat
        # Bass: soft round plucks on 1 and 3.
        for k in (0, 2):
            add_tone(buf, t0 + k * beat, midi(root - 12), 1.3, 0.22, decay=4, harmonics=((1, 1), (2, 0.15)), wrap=True)
        # Broken-chord accompaniment in eighths.
        pattern = [0, 1, 2, 1, 0, 1, 2, 1]
        for i, p in enumerate(pattern):
            add_tone(buf, t0 + i * beat / 2, midi(triad[p] - 12), 0.7, 0.09, decay=5, harmonics=MARIMBA, wrap=True)
        # Melody: chord tones on strong beats, gentle steps between, with rests.
        rhythm = rng.choice([[0, 1, 1.5, 2, 3], [0, 1, 2, 2.5, 3], [0, 1.5, 2, 3], [0, 0.5, 1, 2, 3.5]])
        if bar % 4 == 3:
            rhythm = [0, 1, 2]  # breathe at the end of each phrase
        for r in rhythm:
            strong = r in (0, 2)
            if strong:
                note = rng.choice([n + 12 for n in triad if n + 12 <= 84] or triad)
            else:
                note = rng.choice(scale)
            add_tone(buf, t0 + r * beat, midi(note), 1.1, 0.2, decay=5, harmonics=MARIMBA, wrap=True)
    # A sparkle of bell at the top of each 4-bar phrase.
    for phrase in range(3):
        add_tone(buf, phrase * 16 * beat, midi(89), 1.6, 0.05, decay=4, harmonics=BELL, wrap=True)
    write('music', buf, gain=0.8)


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    sfx()
    music()
    print('Wrote', sorted(p.name for p in OUT.glob('*.wav')))
