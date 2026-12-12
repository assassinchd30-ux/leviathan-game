#!/usr/bin/env python3
"""One-off: alpha-feather opaque terrain patch tiles (run once; skips already-feathered)."""
import math
from PIL import Image
def ss(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
for name, mode in (("mud", "ellipse"), ("highland", "ellipse"), ("stone_road", "strip")):
    p = f"assets/sprites/terrain_{name}.png"
    im = Image.open(p).convert("RGBA"); w, h = im.size; px = im.load()
    if px[0, 0][3] < 255: print(name, "already feathered"); continue
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            nx, ny = (x + .5) / w * 2 - 1, (y + .5) / h * 2 - 1
            f = (1 - ss(0.62, 1.0, math.hypot(nx, ny))) if mode == "ellipse" else (1 - ss(0.68, 1.0, abs(ny)))
            px[x, y] = (r, g, b, int(a * f))
    im.save(p); print(name, "feathered")
