"""Foley and the out-of-tune theme on the little television in Chapter Four."""
from motifs37 import (s, np, time, blank, hz, strike, mix, tone, sine, write,
                      noise, env, ring, frames, space, fs, shape)


def questions():
    for i, material in enumerate(["door", "wood", "frame"]):
        for k in [0, 1]:
            s.restart(f"{material}_{k}")
            t = time(.428)
            amount = .047 + k * .049
            f = (172., 132., 254.)[i] - 23 * k
            a = tone(f + 66. * np.exp(-t * 53), t) * env(t, .0008, amount)
            for ratio in [1.586, 2.96, 6.19]:
                a += .47 * ring(t, f * ratio, amount * .72)
            a += noise(t, 217, 6197) * env(t, .0006, .009)
            if i == 2:
                a += .32 * ring(t, 2773.1, .113)
            x = blank(.435)
            mix(x, a, .003, 1., [0., -.61, .61][i])
            write(f"r37_{material}{k}", space(x, .27, .464), .638, .089 + k * .032, ogg=True)


def evening():
    s.restart("the card in the window")
    duration = 25.6
    x = blank(duration)
    t = time(duration)
    for i in [0, 1]:
        room = .088 * noise(t, 279, 491) + noise(t, 822, 6823) * .052
        room += .018 * sine(100., t, .216 * i) + .083 * sine(78.125, t, .438 * i)
        x[:, i] += room * (.84 + .107 * sine(5 / duration, t))
    for i in range(294):
        t0 = s.rng.uniform(0., duration - .1)
        y = time(.099)
        steam = noise(y, 1541, 9244) * env(y, .0003, .0044)
        mix(x, steam, t0, s.rng.uniform(.032, .193), s.rng.uniform(-.919, -.516))
    for i, note in enumerate([59, 66, 71, 64, 62, 73, 71, 66]):
        strike(x, .413 + i * 3.2, note - 12, .063, 1.25, -.17)
    write("r37_evening", space(x, .246, 1.19, wrap=True), .47, .091, ogg=True, cut=False)

    x = blank(6.4)
    for i, n in enumerate([66, 69, 71, 74, 76, 71, 69, 62, 66, 71, 69, 62, 64, 66, 59, 62]):
        start = i * .4 + .009
        strike(x, start, n + 12, .177, .203, .0, .00048)
        t = time(.354)
        flute = tone(hz(n) * (1 + .008 * sine(7., t)), t)
        flute += .27 * tone(hz(n + 12), t)
        mix(x, flute * env(t, .035, .09), start, .164)
        if i % 2 == 1:
            strike(x, start + .184, n + 14, .117, .091, .0)
    write("r37_launch", fs(space(x, .124, .389, wrap=True), 409., 3990.), .647, .113, ogg=True)
    t = time(1.787)
    x = .143 * noise(t, 447., 5981.) * shape(t, (0, 0), (.12, .9), (1.32, 1.), (1.53, .0))
    for i in range(113):
        f = s.rng.uniform(400., 2937.)
        u = time(.143)
        mix(x, tone(f * (1 + 5.67 * u), u) * env(u, .002, .014), .04 + i * .013, .117)
    write("r37_water", space(x, .173, .473), .68, .131, ogg=True)
    t = time(.38)
    clink = .63 * ring(t, 1553., .055) + .51 * ring(t, 1427., .063)
    clink += .32 * ring(t, 4017., .043) + .79 * ring(t, 461., .031)
    write("r37_ceramic", clink, .64, .08, ogg=True)


def broken():
    s.restart("moving print")
    x = blank(19.2)
    for i in range(3):
        t = time(6.39)
        rise = tone(79.25 + sine(.53, t, i) * 6., t)
        rise += .43 * tone(153.74 + sine(.61, t) * 13., t)
        mix(x, rise * env(t, .619, 1.496), 6.4 * i, .224, .39 * (-1) ** i)
        for j in range(4):
            strike(x, 6.4 * i + .456 * j, 69. + i * .26 - j * 3, .046, 1.43, .66 * (-1) ** j, .0014)
    t = time(19.2)
    for k in [0, 1]:
        x[:, k] += .054 * noise(t, 101., 249.) + .037 * noise(t, 621., 1738.)
        x[:, k] += .142 * sine((981 + k * 19) / 19.2, t) * (.53 + .47 * sine(9 / 19.2, t, .09))
    write("r37_broken", space(x, .36, 2.62, wrap=True), .76, .107, ogg=True, cut=False)


if __name__ == "__main__":
    questions()
    evening()
    broken()
