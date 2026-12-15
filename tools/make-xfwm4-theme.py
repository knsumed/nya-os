#!/usr/bin/env python3
"""Draw the Nya window-border theme (xfwm4) as XPM images.

TempleOS look: blue title bar, white text, a double blue/white line around
every window, square buttons (red close). Run it to regenerate:
    python3 tools/make-xfwm4-theme.py config/includes.chroot/usr/share/themes/Nya/xfwm4
"""
import os
import sys

TITLE_H = 26     # title bar height
BORDER = 5       # side and bottom border width (wide enough to grab and resize)
BTN_W = 24

COLORS = {
    "active": {"title": "#0000AA", "frame": "#0000AA"},
    "inactive": {"title": "#7474B8", "frame": "#7474B8"},
}
WHITE, RED, RED_HOVER, YELLOW = "#FFFFFF", "#AA0000", "#DD2222", "#FFFF55"


def xpm(path, rows, palette):
    """rows: list of strings, one char per pixel; palette: char -> colour."""
    name = os.path.basename(path).replace("-", "_").replace(".", "_")
    h, w = len(rows), len(rows[0])
    lines = [f"/* XPM */", f"static char * {name}[] = {{", f'"{w} {h} {len(palette)} 1",']
    lines += [f'"{k} c {v}",' for k, v in palette.items()]
    lines += [f'"{r}",' for r in rows[:-1]] + [f'"{rows[-1]}"', "};"]
    with open(path, "w") as fh:
        fh.write("\n".join(lines) + "\n")


def edge(width):
    """Border cross-section, outside -> inside: blue, white, blue, blue, blue."""
    return ("bwbbb" + "b" * width)[:width]


GLYPHS = {
    "hide": ["..........",
             "..........",
             "..........",
             "..........",
             "..........",
             "..........",
             "..........",
             "..######..",
             "..######..",
             ".........."],
    "maximize": [".########.",
                 ".########.",
                 ".#......#.",
                 ".#......#.",
                 ".#......#.",
                 ".#......#.",
                 ".#......#.",
                 ".#......#.",
                 ".########.",
                 ".........."],
    "maximize-toggled": ["...######.",
                         "...#....#.",
                         ".######.#.",
                         ".######.#.",
                         ".#....#.#.",
                         ".#....###.",
                         ".#....#...",
                         ".######...",
                         "..........",
                         ".........."],
    "close": ["#........#",
              ".#......#.",
              "..#....#..",
              "...#..#...",
              "....##....",
              "....##....",
              "...#..#...",
              "..#....#..",
              ".#......#.",
              "#........#"],
}


def button(kind, state, look):
    """A 24x26 button: the title bar top lines, then a square with a glyph."""
    title = COLORS[look]["title"]
    is_close = kind == "close"
    box = {"normal": RED if is_close else title, "prelight": RED_HOVER if is_close else "#2A2AD0",
           "pressed": YELLOW}[state]
    BLUE_INK = "#0000AA"
    fg = BLUE_INK if state == "pressed" else WHITE
    pal = {"b": COLORS[look]["frame"], "w": WHITE, "t": title, "x": box, "o": WHITE, "g": fg}
    rows = []
    for y in range(TITLE_H):
        if y < 3:
            rows.append(("bwb"[y]) * BTN_W)
            continue
        row = ""
        for x in range(BTN_W):
            in_box = 2 <= x <= 21 and 5 <= y <= 23
            on_outline = in_box and (x in (2, 21) or y in (5, 23)) and not is_close
            gx, gy = x - 7, y - 9
            glyph = GLYPHS.get(kind)
            if glyph and 0 <= gx < 10 and 0 <= gy < 10 and glyph[gy][gx] == "#":
                row += "g"
            elif on_outline:
                row += "o"
            elif in_box:
                row += "x"
            else:
                row += "t"
        rows.append(row)
    return rows, pal


def main(out):
    os.makedirs(out, exist_ok=True)
    for look, c in COLORS.items():
        pal = {"b": c["frame"], "w": WHITE, "t": c["title"]}
        title_rows = ["b" * 8, "w" * 8, "b" * 8] + ["t" * 8] * (TITLE_H - 3)
        for i in range(1, 6):
            xpm(f"{out}/title-{i}-{look}.xpm", title_rows, pal)
        side = edge(BORDER)
        top_left = [("b" * BORDER), ("b" + "w" * (BORDER - 1)), ("bw" + "b" * (BORDER - 2))]
        top_left += [side[:2] + "b" * (BORDER - 2)] * (TITLE_H - 3)
        xpm(f"{out}/top-left-{look}.xpm", top_left, pal)
        xpm(f"{out}/top-right-{look}.xpm", [r[::-1] for r in top_left], pal)
        xpm(f"{out}/left-{look}.xpm", [side], pal)
        xpm(f"{out}/right-{look}.xpm", [side[::-1]], pal)
        bottom = [ch * 8 for ch in side[::-1]]
        xpm(f"{out}/bottom-{look}.xpm", bottom, pal)
        corner = []
        for y in range(BORDER):
            yy = BORDER - 1 - y
            corner.append("".join("w" if (x == 1 and yy >= 1) or (yy == 1 and x >= 1) else "b" for x in range(BORDER)))
        xpm(f"{out}/bottom-left-{look}.xpm", corner, pal)
        xpm(f"{out}/bottom-right-{look}.xpm", [r[::-1] for r in corner], pal)
        for kind in ("close", "hide", "maximize", "maximize-toggled", "menu", "shade", "shade-toggled", "stick", "stick-toggled"):
            for state in ("normal", "prelight", "pressed"):
                rows, bpal = button(kind if kind in GLYPHS else "none", state, look)
                if kind not in GLYPHS:
                    rows = ["bwb"[y] * BTN_W if y < 3 else "t" * BTN_W for y in range(TITLE_H)]
                suffix = look if state == "normal" else state
                if look == "inactive" and state != "normal":
                    continue
                xpm(f"{out}/{kind}-{suffix}.xpm", rows, bpal)
    with open(f"{out}/themerc", "w") as fh:
        fh.write("\n".join([
            "# Nya OS window borders (TempleOS colours)",
            "active_text_color=#FFFFFF",
            "inactive_text_color=#FFFFFF",
            "title_shadow_active=false",
            "title_shadow_inactive=false",
            "full_width_title=true",
            "title_alignment=left",
            "title_horizontal_offset=6",
            "title_vertical_offset_active=2",
            "title_vertical_offset_inactive=2",
            "button_offset=4",
            "button_spacing=2",
            "maximized_offset=0",
            "",
        ]))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "config/includes.chroot/usr/share/themes/Nya/xfwm4")
