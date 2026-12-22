"""Generates all sound effects and music with numpy. Run from the repo root: python tools/art/make_audio.py"""
import pathlib
import wave

import numpy as np

SR = 22050
OUT = pathlib.Path("assets/audio")
rng = np.random.default_rng(29)
NAMES = {n: i for i, n in enumerate(["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"])}


def hz(note):
    return 440.0 * 2 ** ((NAMES[note[:-1]] + 12 * (int(note[-1]) + 1) - 69) / 12)


def pluck(freq, dur, bright=0.5, damp=0.996):
    """Karplus-Strong: a burst of noise in a loop as long as one string wave sounds like a guitar string."""
    n, period = int(SR * dur), max(int(SR / freq), 2)
    buf = rng.uniform(-1, 1, period)
    for _ in range(int((1 - bright) * 6)):
        buf = (buf + np.roll(buf, 1)) / 2
    out = np.empty(n)
    for start in range(0, n, period):
        k = min(period, n - start)
        out[start:start + k] = buf[:k]
        buf = damp * (buf + np.roll(buf, 1)) / 2
    fade = min(int(SR * .02), n)
    out[-fade:] *= np.linspace(1, 0, fade)
    return out / (np.abs(out).max() + 1e-6)


def tone(freq, dur, shape="square", decay=8.0, slide=0.0):
    t = np.arange(int(SR * dur)) / SR
    ph = np.cumsum(freq * (1 + slide * t / dur)) / SR % 1
    w = {"square": np.where(ph < .5, 1.0, -1.0), "pulse": np.where(ph < .25, 1.0, -1.0), "tri": 4 * np.abs(ph - .5) - 1, "sine": np.sin(2 * np.pi * ph)}[shape]
    return w * np.exp(-decay * t)


def noise(dur, decay, low=1):
    n = rng.uniform(-1, 1, int(SR * dur))
    if low > 1:
        n = np.convolve(n, np.ones(low) / low, "same") * low ** .5
    return n * np.exp(-decay * np.arange(n.size) / SR)


def kick():
    t = np.arange(int(SR * .16)) / SR
    return np.sin(2 * np.pi * np.cumsum(50 + 130 * np.exp(-30 * t)) / SR) * np.exp(-18 * t)


def snare():
    return noise(.14, 26) * .7 + np.pad(tone(190, .08, "tri", 30), (0, int(SR * .14) - int(SR * .08))) * .5


def choir(notes, dur):
    """People singing "aah": every voice wobbles a little, and the loud overtones make the vowel."""
    t = np.arange(int(SR * dur)) / SR
    out = np.zeros(t.size)
    for v, note in enumerate(notes):
        ph = np.cumsum(hz(note) * (1 + .008 * np.sin(2 * np.pi * (5.2 + .3 * v) * t + v))) / SR
        for k in range(1, 16):
            f = hz(note) * k
            loud = sum(a * np.exp(-((f - at) / wide) ** 2) for at, wide, a in ((700, 180, 1.0), (1150, 200, .6), (2700, 300, .2)))
            out += (loud + .15 / k) * np.sin(2 * np.pi * k * ph)
    return out * np.minimum(t / .06, 1) * np.minimum((dur - t) / .3, 1)


def add(track, at, sound, gain):
    """Mixes in place; sound past the end wraps to the start, so music loops without a gap."""
    i = int(at * SR) % track.size
    for s in range(0, sound.size, track.size):
        part = sound[s:s + track.size]
        k = min(part.size, track.size - i)
        track[i:i + k] += part[:k] * gain
        track[:part.size - k] += part[k:] * gain


def save(name, x, peak=.8):
    x = x / (np.abs(x).max() + 1e-6) * peak
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR)
        f.writeframes((x * 32767).astype("<i2").tobytes())


CHORDS = {"Am": ["A2", "E3", "A3", "C4", "E4"], "F": ["F2", "C3", "F3", "A3", "C4"], "C": ["C3", "G3", "C4", "E4", "G4"], "G": ["G2", "D3", "G3", "B3", "D4"],
          "Em": ["E2", "B2", "E3", "G3", "B3"], "Dm": ["D3", "A3", "D4", "F4", "A4"], "E": ["E2", "B2", "E3", "G#3", "B3"], "A#": ["A#2", "F3", "A#3", "D4", "F4"]}


def drive(x, amount):
    return np.tanh(x * amount) / np.tanh(amount)


def band(bpm, bars, lead, distortion=1.0, busy=1.0, beats=4):
    beat = 60 / bpm
    size = int(SR * beat * beats * len(bars))
    gtr, rest = np.zeros(size), np.zeros(size)
    for b, chord in enumerate(bars):
        notes, t0 = CHORDS[chord], b * beats * beat
        for k in range(beats * 2):  # arpeggio in eighths
            add(gtr, t0 + k * beat / 2, pluck(hz(notes[[0, 2, 3, 4, 2, 3, 4, 3][k % 8]]), beat * 1.1, .6), .5)
        if busy > 1:
            for k in (0, 1.5, 3):
                for j, n in enumerate(notes[:3]):
                    add(gtr, t0 + k * beat + j * .006, pluck(hz(n), beat * .8, .9), .55)
        for k in range(beats):
            add(rest, t0 + k * beat, tone(hz(notes[0]) / (1 if hz(notes[0]) < 100 else 2), beat * .9, "tri", 3), .5)
            if k % 2 == 0:
                add(rest, t0 + k * beat, kick(), .9)
            else:
                add(rest, t0 + k * beat, snare(), .5)
            for h in range(2 if busy <= 1 else 4):
                add(rest, t0 + (k + h / (2 if busy <= 1 else 4)) * beat, noise(.03, 120), .16)
    for start, note, length in lead:
        add(gtr, start * beat, pluck(hz(note), length * beat * 1.3, .95), .85)
        add(rest, start * beat, tone(hz(note), length * beat, "pulse", 3), .10)
    return drive(gtr, distortion) * .8 + rest * .75


def riff(pattern, repeat_every, count, shift=0.0):
    return [(shift + r * repeat_every + s, n, d) for r in range(count) for s, n, d in pattern]


RUN_LEAD = [(0, "A4", .5), (.5, "C5", .5), (1, "D5", .5), (1.5, "E5", 1), (3, "D5", .5), (3.5, "C5", .5), (4, "A4", 1), (5.5, "G4", .5), (6, "A4", 1.5),
            (8, "E5", .5), (8.5, "G5", .5), (9, "E5", .5), (9.5, "D5", 1), (11, "C5", .5), (11.5, "D5", .5), (12, "B4", 1), (13, "D5", .5), (13.5, "B4", .5), (14, "G4", 1.5)]
BOSS_LEAD = [(0, "E4", .5), (.5, "E4", .5), (1, "G4", .5), (1.5, "E4", .5), (2, "A#4", 1), (3, "A4", .5), (3.5, "G4", .5), (4, "E4", .5), (4.5, "E4", .5), (5, "B4", .5), (5.5, "A#4", .5), (6, "A4", .5), (6.5, "G4", .5), (7, "F4", 1)]
BIRTHDAY = [(-1, "G4", .75), (-.25, "G4", .25), (0, "A4", 1), (1, "G4", 1), (2, "C5", 1), (3, "B4", 2), (5, "G4", .75), (5.75, "G4", .25), (6, "A4", 1), (7, "G4", 1), (8, "D5", 1), (9, "C5", 2),
            (11, "G4", .75), (11.75, "G4", .25), (12, "G5", 1), (13, "E5", 1), (14, "C5", 1), (15, "B4", 1), (16, "A4", 1.5), (17, "F5", .75), (17.75, "F5", .25), (18, "E5", 1), (19, "C5", 1), (20, "D5", 1), (21, "C5", 2.5)]


def seq(*parts):
    return np.concatenate(parts)


def build():
    OUT.mkdir(parents=True, exist_ok=True)
    a_part, b_part = ["Am", "F", "C", "G"], ["Dm", "Am", "F", "E"]
    save("music_menu", band(96, a_part * 2, []), .55)
    save("music_run", band(126, (a_part * 2 + b_part + a_part), riff(RUN_LEAD, 16, 1, 16) + riff(RUN_LEAD, 16, 1, 48), 1.4), .6)
    save("music_late", band(150, (a_part * 2 + b_part + a_part), riff(RUN_LEAD, 16, 2) + riff(RUN_LEAD, 16, 1, 48), 3.0, 2), .6)
    save("music_boss", band(160, ["Em", "Em", "A#", "Em"] * 2, riff(BOSS_LEAD, 8, 4), 5.0, 2), .62)
    save("music_party", band(132, ["C", "G", "G", "C", "C", "F", "C", "C"], [(s + 0, n, d) for s, n, d in BIRTHDAY], 1.2, 1, 3), .65)
    for i, n in enumerate(["A4", "C5", "E5"]):
        save(f"note_{i + 1}", drive(pluck(hz(n), .28, .9, .985), 2), .5)
    save("wave", drive(sum(pluck(hz(n), .8, 1) for n in ("A2", "E3", "A3")), 5) * np.linspace(1, 0, int(SR * .8)), .7)
    save("hit", noise(.05, 60, 2) + tone(220, .05, "square", 50, -.5) * .5, .4)
    save("pop", tone(330, .09, "square", 26, .9) + noise(.09, 50) * .4, .45)
    save("gem", seq(tone(988, .04, "pulse", 10), tone(1319, .08, "pulse", 24)), .3)
    step = int(SR * .07)
    save("level_up", sum(np.pad(tone(hz(n), .5, "pulse", 5), (step * i, step * (4 - i))) for i, n in enumerate(["A4", "C#5", "E5", "A5", "C#6"])), .55)
    save("card", seq(tone(660, .05, "pulse", 8), tone(990, .1, "pulse", 16)), .45)
    save("hurt", tone(180, .18, "square", 14, -.6) + noise(.18, 24, 3) * .5, .6)
    save("boss", drive(sum(tone(hz(n), 1.3, "square", 2.2) for n in ("E2", "A#2", "E3")) + noise(1.3, 4, 6), 2), .75)
    save("boom", noise(.5, 9, 9) + np.pad(kick(), (0, int(SR * .5) - int(SR * .16))) * 1.4, .7)
    save("dash", noise(.25, 10, 3) * np.linspace(.2, 1, int(SR * .25)), .4)
    save("shot", tone(520, .1, "tri", 20, -.7), .4)
    save("game_over", seq(*[pluck(hz(n), d, .7) for n, d in (("E4", .3), ("D4", .3), ("C4", .3), ("A3", 1.2))]), .65)
    save("heal", seq(tone(660, .08, "sine", 6), tone(880, .16, "sine", 10)), .4)
    bounce = tone(170, .14, "sine", 20, -.5) + noise(.14, 60, 4) * .4
    save("bounce", bounce, .6)
    save("stamp", noise(.24, 20, 7) * .8 + np.pad(kick(), (0, int(SR * .24) - int(SR * .16))) * 1.6, .75)
    trill = np.arange(int(SR * .3)) / SR
    save("whistle", tone(2100, .3, "sine", 3) * (.6 + .4 * np.sign(np.sin(2 * np.pi * 28 * trill))), .35)
    save("snow", noise(.45, 3, 2) * np.sin(np.linspace(0, np.pi, int(SR * .45))), .4)
    save("choir", choir(("A3", "C#4", "E4", "A4"), .9), .6)
    save("laugh", seq(*[np.pad(tone(f, .08, "pulse", 14, -.3), (0, int(SR * .04))) for f in (520, 470, 430, 390)]), .4)
    save("power", seq(*[tone(hz(n), .07, "square", 5) for n in ("A3", "C#4", "E4", "A4", "C#5")], tone(hz("E5"), .35, "square", 6)), .55)
    print(f"audio: {len(list(OUT.glob('*.wav')))} files, {sum(p.stat().st_size for p in OUT.glob('*.wav')) / 1e6:.1f} MB raw")


if __name__ == "__main__":
    build()
