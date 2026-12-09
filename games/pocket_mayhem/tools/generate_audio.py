"""Generate original short UI sounds; no third-party sound samples."""
import math
import struct
import wave
from pathlib import Path

OUTPUT = Path(__file__).resolve().parents[1] / 'assets' / 'audio'
RATE = 22050

def write(name, duration, voices):
    data = []
    for n in range(int(duration * RATE)):
        t = n / RATE
        value = 0.0
        for frequency, start, length, amplitude in voices:
            age = t - start
            if 0 <= age < length:
                envelope = min(1, age / .008) * math.exp(-age * 7 / length)
                value += amplitude * envelope * (
                    math.sin(2 * math.pi * frequency * age)
                    + .2 * math.sin(2 * math.pi * frequency * 2.01 * age))
        data.append(struct.pack('<h', int(max(-1, min(1, value)) * 26000)))
    with wave.open(str(OUTPUT / f'{name}.wav'), 'wb') as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(b''.join(data))

OUTPUT.mkdir(parents=True, exist_ok=True)
write('click', .12, [(780, 0, .1, .3)])
write('tap', .19, [(560, 0, .16, .25), (1120, .01, .1, .08)])
write('launch', .3, [(330, 0, .12, .2), (660, .08, .17, .22)])
write('win', .9, [(523.25, 0, .5, .26), (659.25, .12, .5, .24),
                  (783.99, .24, .6, .2), (1046.5, .4, .45, .16)])
write('miss', .35, [(392, 0, .18, .2), (293.66, .1, .23, .17)])

# Original 32-second, loopable pentatonic music-box arrangement. Each phrase
# leaves a natural breath; all note tails finish before the loop boundary.
melody = [60, 67, 69, 64, 67, 72, 69, 67, 62, 69, 74, 67, 64, 69, 67, 62,
          57, 64, 67, 69, 72, 67, 64, 60, 55, 62, 67, 69, 64, 62, 60, 67]
voices = []
for index, note in enumerate(melody):
    voices.append((440 * 2 ** ((note - 69) / 12), index * .94, 1.45, .16))
for bar, chord in enumerate([(48, 55, 60), (50, 57, 62), (45, 52, 57), (43, 50, 55)] * 2):
    for step, note in enumerate(chord):
        voices.append((440 * 2 ** ((note - 69) / 12), bar * 3.76 + step * .12, 2.4, .07))
write('workshop', 32, voices)
