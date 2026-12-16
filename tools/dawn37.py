"""The same five-note gesture in three different rooms. Music and effects."""
from motifs37 import (s, np, time, blank, strike, mix, tone, sine, write,
                      noise, env, ring, frames, space, fs, shape, hz)


def piano(x, start, midi, velocity, side=.0, length=1.17):
    t = time(length * 5)
    a = t * 0.
    fundamental = hz(midi)
    for n, level in enumerate([1, .71, .364, .24, .211, .132, .097, .054, .046, .021], 1):
        f = fundamental * n * np.sqrt(1 + .00021 * n ** 2)
        beating = sine(f, t) + .63 * sine(f * 1.00157, t, .061)
        beating += .34 * sine(f * .99873, t, .089)
        a += beating * level * env(t, .0033, length / n ** .47)
        a += .18 * level * sine(f * 1.00326, t) * env(t, .0009, .079)
    a += .12 * noise(t, 143., 2381.) * env(t, .00061, .013)
    mix(x, a, start, velocity, side)


def daylight():
    s.restart("the reel after the reel")
    x = blank(44.)
    progression = [(37, 44, 52), (33, 40, 49), (40, 47, 56), (35, 42, 54),
                   (37, 44, 52), (33, 40, 49), (35, 42, 54), (40, 47, 56)]
    melody = [[64, 68, 73, 76, 75], [73, 68, 71, 64], [66, 68, 69, 68, 64],
              [63, 66, 71], [64, 68, 73, 76, 80], [81, 76, 73, 68], [66, 68, 71, 75, 78], [76, 68, 64]]
    for i, chord in enumerate(progression):
        start = .37 + i * 4.8
        piano(x, start, chord[0], .139, -.41, 1.97)
        for j, k in enumerate([1, 2, 1, 2, 2]):
            piano(x, start + .58 + j * .74, chord[k] + (5 if j == 3 else 0), .083, -.16, 1.43)
        for j, note in enumerate(melody[i]):
            piano(x, start + (.091, .681, 1.89, 3.071, 3.643)[j], note, .166 - .009 * j, .213, 1.294)
    piano(x, 39., 52, .143, -.31, 1.8)
    piano(x, 39.09, 59, .119, .214, 1.613)
    piano(x, 39.311, 68, .126, .318, 1.584)
    x = space(space(x, .398, 1.411), .184, 2.161)
    write("r37_piano", s.fade(fs(x, 29, 8916), .001, 1.261), .776, .108, ogg=True)


def migration():
    s.restart("move the father")
    x = blank(13.1)
    t = time(10.)
    for i in range(2):
        f = 46.249 + 2.314 * t + .846 * i + 2.46 * sine(.414, t, .373 * i)
        a = tone(f, t) * .168 + tone(f * 2.096, t) * .087 + tone(f * 3., t) * .094
        a += noise(t, 376., 701.) * .042 + noise(t, 1632., 4928.) * .01
        a *= shape(t, (0, 0), (1, .56), (4.3, .86), (5, .126), (7, .642), (9.31, 1.), (9.88, 0))
        x[:len(t), i] += a
    for i in range(16):
        t0 = 1.81 + i * .471
        u = time(.721)
        step = fs(noise(u, 76, 887), 36., 629) * env(u, .004, .07)
        step += 2. * ring(u, 82.44 + 17 * (i % 2), .071)
        scrape = noise(u, 510., 4136.) * env(u, .03, .119)
        mix(x, step + scrape * .068, t0, .14 + .013 * i, .79 * np.cos(i * .31))
    for n in range(5):
        strike(x, 6.93 + n * .497, [64, 68, 73, 76, 75][n], .131, .734, n * .18 - .36)
    write("r37_escape", space(x, .253, 1.119), .733, .087, ogg=True)


def quiet():
    for idx, key in enumerate(["silver", "bleach", "sepia"]):
        s.restart(key)
        x = blank(28.4)
        for i in range(7):
            start = i * 3.28 + .097
            t = time(5.38)
            midi = [37, 33, 40, 35, 37, 33, 40][i]
            f = hz(midi)
            if idx == 0:
                f = f * (1. + i * .013)
            a = .181 * sine(f, t) + .117 * sine(f * 1.502, t) + .122 * sine(f * 2.003, t)
            a += .146 * sine(f + .216, t) + noise(t, 116., 481.) * .021
            mix(x, a * np.sin(np.pi * t / 5.38) ** 2, start, .87, (-1) ** i * .289)
            if idx < 2:
                strike(x, start + .71, midi + (35.57 if idx == 0 else 36), .249, 1.18, .279)
            elif i > 2:
                piano(x, start, midi + 24, .144, -.213, 1.381)
        if idx == 1:
            u = time(11.)
            gust = (noise(u, 127., 693.) * .056 + noise(u, 974., 4671.) * .031) * env(u, 1.18, 3.36)
            mix(x, gust, 1.49, 1.)
        write("r37_" + key, s.fade(space(x, .37, 1.46), .09, 3.821), .68, .092, ogg=True)


if __name__ == "__main__":
    daylight()
    migration()
    quiet()
