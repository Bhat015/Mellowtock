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
