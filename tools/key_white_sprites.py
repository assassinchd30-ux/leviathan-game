#!/usr/bin/env python3
"""Border-connected white keying + soft defringe for assets/sprites PNGs.
Interior whites (snow, sparks, gauges) are preserved; portraits/terrain tiles are skipped."""
import sys, glob, os
from collections import deque
from PIL import Image
SKIP = ("portrait_", "enemy_commander_portrait", "terrain_")
def key(path):
    im = Image.open(path).convert("RGBA"); w, h = im.size; px = im.load()
    def white(x, y):
        r, g, b, a = px[x, y]; return a > 0 and r >= 245 and g >= 245 and b >= 245
    seen = bytearray(w * h); q = deque()
    for x in range(w):
        for y in (0, h - 1): q.append((x, y))
    for y in range(h):
        for x in (0, w - 1): q.append((x, y))
    n = 0
    while q:
        x, y = q.popleft()
        if x < 0 or y < 0 or x >= w or y >= h or seen[y * w + x]: continue
        seen[y * w + x] = 1
        if px[x, y][3] == 0 or white(x, y):
            if px[x, y][3] != 0: n += 1
            px[x, y] = (255, 255, 255, 0)
            q.extend(((x+1,y),(x-1,y),(x,y+1),(x,y-1)))
    if n == 0: return 0
    # defringe: near-white semi pixels touching transparency get faded
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0 or min(r, g, b) < 225: continue
            adj = any(0 <= x+dx < w and 0 <= y+dy < h and px[x+dx, y+dy][3] == 0
                      for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)))
            if adj:
                t = (min(r, g, b) - 225) / 30.0
                px[x, y] = (r, g, b, int(a * max(0.0, 1.0 - t)))
    im.save(path); return n
for p in sorted(glob.glob("assets/sprites/*.png")):
    if os.path.basename(p).startswith(SKIP): continue
    n = key(p)
    if n: print(os.path.basename(p), n)
