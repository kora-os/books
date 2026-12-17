from math import sin, cos, pi
mode(512, 384)

def spiro(R, r, d, c, turns):
    k = (R - r) / r
    px, py = 256 + R - r + d, 192
    for i in range(1, 120 * turns + 1):
        t = i * 2 * pi / 120
        x = int(256 + (R - r) * cos(t) + d * cos(k * t))
        y = int(192 + (R - r) * sin(t) - d * sin(k * t))
        line(px, py, x, y, c)
        px, py = x, y

spiro(170, 62, 62, 12, 31)
spiro(120, 45, 45, 11, 3)
spiro(70, 26, 24, 14, 13)
