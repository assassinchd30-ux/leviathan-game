#!/usr/bin/env python3
"""Reports which sprites listed in data/sprite_manifest.json are present in assets/sprites/.

Usage: python3 tools/validate_sprites.py [--readme]
  --readme  regenerates assets/sprites/README.md from the manifest.
"""
import json
import os
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = os.path.join(ROOT, "data", "sprite_manifest.json")
SPRITES = os.path.join(ROOT, "assets", "sprites")


def png_size(path):
	with open(path, "rb") as f:
		head = f.read(24)
	if head[:8] != b"\x89PNG\r\n\x1a\n":
		return None
	return struct.unpack(">II", head[16:24])


def main():
	with open(MANIFEST) as f:
		manifest = json.load(f)
	sprites = manifest["sprites"]
	if "--readme" in sys.argv:
		lines = ["# Sprite drop folder", "",
			"Drop transparent PNGs here using the exact filenames below (`res://assets/sprites/<id>.png`).",
			"Missing files fall back to the built-in vector art, so you can add sprites one at a time.", "",
			manifest.get("pivot_note", ""), "",
			"Variants: if `variants` > 1 the game also looks for `<id>_1.png` .. `<id>_N.png` and picks one per object (falls back to `<id>.png`).", "",
			"Run `python3 tools/validate_sprites.py` to see which files are still missing.", "",
			"| File | Category | Size (px) | Pivot (px) | Footprint rx,ry | Variants | Notes |",
			"|---|---|---|---|---|---|---|"]
		for sid, d in sprites.items():
			fp = d.get("footprint")
			lines.append("| `%s.png` | %s | %dx%d | %d,%d | %s | %d | %s |" % (
				sid, d["category"], d["size"][0], d["size"][1], d["pivot"][0], d["pivot"][1],
				("%g,%g" % (fp[0], fp[1])) if fp else "-", d.get("variants", 1), d.get("note", "")))
		with open(os.path.join(SPRITES, "README.md"), "w") as f:
			f.write("\n".join(lines) + "\n")
		print("README.md written")
	present = 0
	for sid, d in sprites.items():
		path = os.path.join(SPRITES, sid + ".png")
		if os.path.exists(path):
			present += 1
			sz = png_size(path)
			want = tuple(d["size"])
			if sz == want:
				flag = ""
			elif sz and want[0] > 0 and want[1] > 0:
				tex_ar = sz[0] / sz[1]
				want_ar = want[0] / want[1]
				scale_x = sz[0] / want[0]
				if abs(tex_ar - want_ar) <= 0.06 * want_ar:
					flag = "  (%dx%d, %.1fx retina -> %dx%d)" % (sz[0], sz[1], scale_x, want[0], want[1])
				else:
					flag = "  WARNING: aspect mismatch %dx%d (ar %.2f) vs manifest %dx%d (ar %.2f)" % (
						sz[0], sz[1], tex_ar, want[0], want[1], want_ar)
			else:
				flag = "  (size %s, manifest %s)" % (sz, want)
			print("OK       %s%s" % (sid, flag))
		else:
			print("MISSING  %s" % sid)
	print("%d/%d sprites present" % (present, len(sprites)))


if __name__ == "__main__":
	main()
