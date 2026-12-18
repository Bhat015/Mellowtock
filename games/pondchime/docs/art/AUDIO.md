# Pondchime audio

The player writes the melody by choosing a path. A lily sounds like a drop
striking a hollow wooden bowl. The low note marks a downbeat and a short
answer settles back on D when a loop closes.

[The synthesizer](../../tools/sounds.py) and its score were written for
Pondchime on 18 December 2026. The [ten WAV files](../../assets/sounds/)
use no samples, recordings, soundfonts, external music or network services.
Each is mono, 44,100 Hz, signed 16-bit PCM.

| File | Sound | Duration | Sample peak |
| --- | --- | --- | --- |
| 0.wav through 7.wav | D4, E4, F♯4, A4, B4, D5, E5, F♯5 in that order | 640 ms each | −13.15 dBFS |
| bass.wav | D3 with a stronger octave for small speakers | 850 ms | −14.89 dBFS |
| bloom.wav | A4, B4, F♯5, then D5 over D4 | 1,200 ms | −12.77 dBFS |

Each pluck has a 5 ms attack, a rising chirp, a slight pitch drop on the
main tone and two soft reflections. Higher partials die away first. The
final 90 ms fade out. The octave in the closing phrase lands at 480 ms.

## Integration

- Preserve the note indices when saving and replaying a song. Use each WAV
  as a single trigger. Time the next strike from the beat, allowing the
  previous note to ring underneath.
- With Flutter's default audioplayers asset prefix, use
  `AssetSource('sounds/0.wav')` and declare `assets/sounds/` in pubspec.
- Keep the bass occasional. Reserve the flourish for a resolved loop.
  Bound simultaneous voices and avoid boosting gain. Preload before play.
- Silence all layers on mute or background. Preserve visual feedback and
  the ability to finish a pond in silence. On a physical phone check the
  first strike, fast turns, repeated notes, interruption and resume.

## Reproduce and check

Run from the game directory with Python 3.9 or later, standard library only.

```sh
python3 tools/sounds.py --check
python3 tools/sounds.py           # deliberately regenerate and check all ten
```

On 18 December 2026, generation and the read-only check passed locally
(Python 3.9.6, check repeated with 3.13). Combined WAV size was **632,834
bytes**. The check compares samples with the synthesis, validates the PCM
format, headroom and silent endpoints, checks the last 5 ms and enforces a
700,000-byte budget. A separate frequency scan over 50–400 ms found each
lily and the bass within 1 Hz of the intended fundamental. A synthetic
unity-gain mix of four ascending scales with 160 ms spacing, bass every
fourth note and a flourish on the following beat peaked at −7.69 dBFS.
These are asset checks. Physical phone audibility and runtime mixing
still need a listening test.
