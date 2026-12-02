#!/usr/bin/env python3
"""Trace the WOLFR OS reference artwork directly into a clean filled SVG.

Faithful one-step vectorization of the original image: solid filled paths,
black paint, exact eye / stripe / proportions.
"""
from PIL import Image, ImageFilter
import numpy as np
import potrace

SRC = "reference.jpg"
OUT = "wolfr-os.svg"
FILL = "#000000"  # black paint

img = Image.open(SRC).convert("L")
w, h = img.size

# slight median filter to remove JPEG speckle, then threshold
smooth = img.filter(ImageFilter.MedianFilter(3))
a = np.array(smooth)
mark = a < 128  # True where the dark artwork is

# potracer treats 0/False as foreground -> invert
bmp = potrace.Bitmap((~mark).tolist())
path = bmp.trace(turdsize=25, alphamax=1.0, opttolerance=0.4)

def f(v):
    s = f"{v:.1f}"
    return s[:-2] if s.endswith(".0") else s

parts = []
for curve in path:
    seg = f"M {f(curve.start_point.x)} {f(curve.start_point.y)}"
    for c in curve:
        if c.is_corner:
            seg += f" L {f(c.c.x)} {f(c.c.y)} L {f(c.end_point.x)} {f(c.end_point.y)}"
        else:
            seg += (f" C {f(c.c1.x)} {f(c.c1.y)} {f(c.c2.x)} {f(c.c2.y)}"
                    f" {f(c.end_point.x)} {f(c.end_point.y)}")
    parts.append(seg + " Z")

d_attr = "".join(parts)
svg = f'''<?xml version="1.0" encoding="UTF-8"?>
<!-- WOLFR OS brand mark - traced from the original artwork -->
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">
  <title>WOLFR OS</title>
  <path fill="{FILL}" fill-rule="nonzero" stroke="none" d="{d_attr}"/>
</svg>
'''
with open(OUT, "w") as fh:
    fh.write(svg)
print(f"contours: {len(parts)} -> {OUT}")
