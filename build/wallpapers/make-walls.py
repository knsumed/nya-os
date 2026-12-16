#!/usr/bin/env python3
"""Turn the wallpapers in art/wallpapers into Nya OS wallpaper files.

Nya OS (like TempleOS) shows 16 colours at a time. Each wallpaper gets its
own 16-colour theme: the window, bar and accent colours, plus the main colours
of the picture. The picture is resized to the screen (cover, centred) and
shown with those 16 colours (light dithering). The original files are not
changed.

Output: src/Apps/Nya/Walls/W<n>.NYW  (and build/wallpapers/preview-<n>.png)
File format, little endian:
  "NYW1", U16 width, U16 height, 16 x U32 palette (0x00RRGGBB),
  then run-length bytes: (run_length - 1) << 4 | colour, run_length 1..16.
Usage: make-walls.py [repo_root]   (ONLY=6,8 to remake some of them)
"""
import os
import struct
import sys

import numpy as np
from PIL import Image, ImageFilter

ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "..", "..")
SRC = os.path.join(ROOT, "art", "wallpapers")
OUT = os.path.join(ROOT, "src", "Apps", "Nya", "Walls")
PREV = os.path.join(ROOT, "build", "wallpapers")

SCREEN_W, SCREEN_H, BAR_H = 1024, 768, 32
W, H = SCREEN_W, SCREEN_H - BAR_H

# Nya base palette (slot meaning kept: 0 black text, 1 accent, 9 light accent, 15 white)
BASE = [0x10104A, 0x0000AA, 0x00A35C, 0x00AAAA, 0xAA0000, 0xAA00AA, 0xAA5500, 0xC9C9E6,
        0x7474B8, 0x3A3AE0, 0x7CFF9E, 0x55FFFF, 0xFF6B6B, 0xFF55FF, 0xFFFF55, 0xFFFFFF]
CLAIMABLE = [3, 5, 6, 10, 11, 12, 13]  # 2,4,7,8,14 stay fixed: the apps draw with them
TEXT_SLOTS = {3, 5, 6}  # used for text on white: must stay dark enough

# file, black, accent, light accent
WALLS = [
    ("sword-cyan.png",    0x0E1A1C, 0x006F78, 0x8FF0F0),
    ("great-wave.jpg",    0x101418, 0x1F3A5F, 0x9FB4CF),
    ("neko.webp",         0x0E1030, 0x1A1AB8, 0x9CD3F2),
    ("elephant-cyan.png", 0x101818, 0x2E6E73, 0x9FEDED),
    ("sword-rose.png",    0x1C1012, 0x8E3B46, 0xF2B5B5),
    ("elephant-rose.png", 0x1C1012, 0x7D3C4A, 0xEDB8B8),
    ("sakura-tree.png",   0x1E0E12, 0x5B4E9E, 0xF4B8C0),
    ("purple-wave.png",   0x1A0828, 0x5E10A0, 0xF2C744),
    ("sakura-branch.png", 0x2A2424, 0xA03A58, 0xF6C6D3, "clean"),
]


def rgb(c):
    return np.array([(c >> 16) & 255, (c >> 8) & 255, c & 255], dtype=np.float64)


def lab(a):
    a = np.asarray(a, dtype=np.float64) / 255.0
    a = np.where(a > 0.04045, ((a + 0.055) / 1.055) ** 2.4, a / 12.92)
    m = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = a @ m.T / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def lum(c):
    a = c / 255.0
    a = np.where(a > 0.04045, ((a + 0.055) / 1.055) ** 2.4, a / 12.92)
    return 0.2126 * a[0] + 0.7152 * a[1] + 0.0722 * a[2]


def contrast_white(c):
    return 1.05 / (lum(c) + 0.05)


def cover(im, clean=False):
    if clean:  # Fine dot pattern on the background: a median filter removes it
        im = im.convert("RGB").filter(ImageFilter.MedianFilter(5))
    if im.mode in ("RGBA", "LA", "P"):
        im = im.convert("RGBA")
        bg = Image.new("RGBA", im.size, (255, 255, 255, 255))
        im = Image.alpha_composite(bg, im)  # as the picture looks on screen
    im = im.convert("RGB")
    sw, sh = im.size
    s = max(W / sw, H / sh)
    nw, nh = round(sw * s), round(sh * s)
    im = im.resize((nw, nh), Image.LANCZOS)
    x, y = (nw - W) // 2, (nh - H) // 2
    return np.asarray(im.crop((x, y, x + W, y + H)), dtype=np.float64)


def kmeans(px, k, iters=12, seed=1):
    rng = np.random.default_rng(seed)
    c = px[rng.choice(len(px), k, replace=False)]
    for _ in range(iters):
        d = ((px[:, None, :] - c[None, :, :]) ** 2).sum(-1)
        lbl = d.argmin(1)
        for i in range(k):
            if (lbl == i).any():
                c[i] = px[lbl == i].mean(0)
    w = np.bincount(lbl, minlength=k) / len(px)
    return c, w


def theme(img, black, accent, light):
    pal = [rgb(c) for c in BASE]
    pal[0], pal[1], pal[9], pal[15] = rgb(black), rgb(accent), rgb(light), rgb(0xFFFFFF)
    small = img[::8, ::8].reshape(-1, 3)
    cents, wts = kmeans(small, 12)
    # Exact flat colours (backgrounds) first, so k-means averages do not blur them
    q = np.round(small).astype(np.int64)
    keys, counts = np.unique(q[:, 0] << 16 | q[:, 1] << 8 | q[:, 2], return_counts=True)
    order = np.argsort(-counts)
    top = [(counts[j] / len(q), np.array([keys[j] >> 16, (keys[j] >> 8) & 255, keys[j] & 255], dtype=np.float64))
           for j in order[:10] if counts[j] / len(q) >= 0.003]
    if top:
        cents = np.concatenate([np.array([t[1] for t in top]), cents])
        wts = np.concatenate([np.array([t[0] for t in top]) + 1.0, wts])
    free = list(CLAIMABLE)
    for i in np.argsort(-wts):
        if wts[i] < 0.004 or not free:
            continue
        c = np.clip(np.round(cents[i]), 0, 255)
        lc = lab(c)
        taken = [i for i in range(16) if i not in free]
        if min(np.linalg.norm(lc - lab(pal[i])) for i in taken) < 9:
            continue  # already close to a colour that is set
        best, bd = None, 1e9
        for s in free:
            if s in TEXT_SLOTS and contrast_white(c) < 3:
                continue
            d = np.linalg.norm(lc - lab(rgb(BASE[s])))
            if d < bd:
                best, bd = s, d
        if best is not None:
            pal[best] = c
            free.remove(best)
    return np.array(pal)


def dither_fast(img, pal, strength=0.75):
    # Same Floyd-Steinberg, but nearest colour through a 32^3 lookup table.
    q = np.arange(32) * 8 + 4
    grid = np.stack(np.meshgrid(q, q, q, indexing="ij"), -1).reshape(-1, 3)
    lut = ((lab(grid)[:, None, :] - lab(pal)[None, :, :]) ** 2).sum(-1).argmin(1).astype(np.uint8)
    lut = lut.reshape(32, 32, 32)
    out = np.zeros((H, W), dtype=np.uint8)
    buf = img.copy()
    for y in range(H):
        row = buf[y]
        nxt = buf[y + 1] if y + 1 < H else None
        for x in range(W):
            p = row[x]
            p[0] = min(max(p[0], 0), 255)
            p[1] = min(max(p[1], 0), 255)
            p[2] = min(max(p[2], 0), 255)
            i = lut[int(p[0]) >> 3, int(p[1]) >> 3, int(p[2]) >> 3]
            out[y, x] = i
            e = (p - pal[i]) * strength
            if not e.any():
                continue
            if x + 1 < W:
                row[x + 1] += e * 0.4375
            if nxt is not None:
                if x > 0:
                    nxt[x - 1] += e * 0.1875
                nxt[x] += e * 0.3125
                if x + 1 < W:
                    nxt[x + 1] += e * 0.0625
    return out


def rle(idx):
    flat = idx.reshape(-1)
    out = bytearray()
    i, n = 0, len(flat)
    while i < n:
        c = flat[i]
        j = i + 1
        while j < n and j - i < 16 and flat[j] == c:
            j += 1
        out.append(((j - i - 1) << 4) | int(c))
        i = j
    return bytes(out)


def main():
    os.makedirs(OUT, exist_ok=True)
    only = [int(a) for a in os.environ.get("ONLY", "").split(",") if a]
    for n, w in enumerate(WALLS):
        fn, black, accent, light = w[:4]
        if only and n not in only:
            continue
        img = cover(Image.open(os.path.join(SRC, fn)), "clean" in w[4:])
        pal = theme(img, black, accent, light)
        idx = dither_fast(img, pal)
        pal_i = [int(p[0]) << 16 | int(p[1]) << 8 | int(p[2]) for p in np.round(pal)]
        data = b"NYW1" + struct.pack("<HH", W, H) + struct.pack("<16I", *pal_i) + rle(idx)
        with open(os.path.join(OUT, "W%d.NYW" % n), "wb") as f:
            f.write(data)
        prev = np.round(pal).astype(np.uint8)[idx]
        Image.fromarray(prev).save(os.path.join(PREV, "preview-%d.png" % n))
        print("W%d.NYW  %-18s %7d bytes  palette %s" % (n, fn, len(data), " ".join("%06X" % c for c in pal_i)))


if __name__ == "__main__":
    main()
