"""Render a GDEL text diagram (.DGM) as an SVG figure.

The .DGM is a character grid drawn by GDEL (1992):
  '|'          vertical link
  '_' runs     horizontal bar under a node, from which its children hang
  WORD         node label: S... = condition, CNT... = connector, else procedure
  '|WORD'      a word glued to the right of a '|' is an iteration label (I01...)

Usage: python3 -I dgm2svg.py IN.DGM OUT.svg [--caption "text"]
Convert to PNG with: rsvg-convert -z 2 OUT.svg -o OUT.png
"""
import html
import re
import sys

args = sys.argv[1:]
caption = None
if '--caption' in args:
    i = args.index('--caption')
    caption = args[i + 1]
    del args[i:i + 2]
src, out = args

raw = open(src, encoding='cp850', errors='replace').read()
rows = [r.rstrip('\r').replace('\f', '') for r in raw.split('\n')]
while rows and not rows[-1].strip():
    rows.pop()
while rows and not rows[0].strip():
    rows.pop(0)

CW, RH, M = 9, 18, 16          # cell width, row height, margin
BOX_H = 14
FONT = "font-family='DejaVu Sans Mono, Courier New, monospace' font-size='11'"

ncols = max((len(r) for r in rows), default=0)
width = ncols * CW + 2 * M
if caption:
    width = max(width, int(len(caption) * 7.2) + 2 * M)
height = len(rows) * RH + 2 * M + (24 if caption else 0)

def x_of(col):
    return M + col * CW

def y_of(row):
    return M + row * RH

lines, shapes, texts = [], [], []

for r, row in enumerate(rows):
    # vertical links: full cell height
    for c, ch in enumerate(row):
        if ch == '|':
            x = x_of(c) + CW / 2
            lines.append((x, y_of(r), x, y_of(r) + RH))
    # horizontal bars: at the bottom of the row
    for m in re.finditer(r'_+', row):
        a, b = m.start(), m.end()
        # a bar starts/ends at the centre of the first/last cell
        lines.append((x_of(a) + CW / 2, y_of(r) + RH, x_of(b - 1) + CW / 2, y_of(r) + RH))
    # words
    for m in re.finditer(r'[A-Z0-9]+', row):
        word, a, b = m.group(), m.start(), m.end()
        if a > 0 and row[a - 1] == '|':
            # iteration label next to a vertical link
            texts.append(f"<text x='{x_of(a) + 2}' y='{y_of(r) + RH / 2 + 4}' {FONT} "
                         f"font-style='italic' fill='#a33'>{html.escape(word)}</text>")
            continue
        # centre the box on the link that reaches it (above or below), if any
        cx = (x_of(a) + x_of(b)) / 2
        for nb in (r - 1, r + 1):
            if 0 <= nb < len(rows):
                hits = [c for c in range(a, b) if c < len(rows[nb]) and rows[nb][c] == '|']
                if hits:
                    cx = x_of(hits[0]) + CW / 2
                    break
        cy = y_of(r) + RH / 2
        w = (b - a) * CW + 8
        top, bot = cy - BOX_H / 2, cy + BOX_H / 2
        if word.startswith('CNT'):
            shapes.append(f"<ellipse cx='{cx}' cy='{cy}' rx='{w / 2 + 2}' ry='{BOX_H / 2 + 1}' "
                          "fill='#eef6ee' stroke='#2a6a2a' stroke-width='1.3'/>")
        elif re.fullmatch(r'S\d+[VF]?', word):
            k = 6
            pts = (f"{cx - w / 2},{cy} {cx - w / 2 + k},{top} {cx + w / 2 - k},{top} "
                   f"{cx + w / 2},{cy} {cx + w / 2 - k},{bot} {cx - w / 2 + k},{bot}")
            shapes.append(f"<polygon points='{pts}' fill='#fff6e5' stroke='#9a6a10' stroke-width='1.3'/>")
            w += 4
        else:
            shapes.append(f"<rect x='{cx - w / 2}' y='{top}' width='{w}' height='{BOX_H}' rx='2' "
                          "fill='#eef2fa' stroke='#24467a' stroke-width='1.3'/>")
        texts.append(f"<text x='{cx}' y='{cy + 4}' text-anchor='middle' {FONT}>{html.escape(word)}</text>")
        # link from the box to the bar under it, and from the link above into the box
        below_bar = any(ch == '_' for ch in row[max(0, a - 1):b + 1])
        if below_bar:
            lines.append((cx, bot, cx, y_of(r) + RH))
            # the label interrupts the '_' run in the text; join both halves
            left = x_of(a - 1) + CW / 2 if a > 0 and row[a - 1] == '_' else cx
            right = x_of(b) + CW / 2 if b < len(row) and row[b] == '_' else cx
            lines.append((left, y_of(r) + RH, right, y_of(r) + RH))
        if not below_bar and r + 1 < len(rows) and any(ch == '|' for ch in rows[r + 1][a:b]):
            lines.append((cx, bot, cx, y_of(r) + RH))
        if r > 0 and any(ch == '|' for ch in rows[r - 1][a:b]):
            lines.append((cx, y_of(r), cx, top))
        # links between the column of '|' above and the box centre
        if r > 0:
            for c in range(a, b):
                if c < len(rows[r - 1]) and rows[r - 1][c] == '|':
                    xv = x_of(c) + CW / 2
                    if abs(xv - cx) > 0.5:
                        lines.append((xv, y_of(r), cx, top))

svg = [f"<svg xmlns='http://www.w3.org/2000/svg' width='{width}' height='{height}' "
       f"viewBox='0 0 {width} {height}'>",
       "<rect width='100%' height='100%' fill='white'/>",
       f"<g transform='translate({(width - (ncols * CW + 2 * M)) / 2},0)'>",
       "<g stroke='#333' stroke-width='1.3' fill='none'>"]
svg += [f"<line x1='{a}' y1='{b}' x2='{c}' y2='{d}'/>" for a, b, c, d in lines]
svg.append('</g>')
svg += shapes + texts
svg.append('</g>')
if caption:
    svg.append(f"<text x='{width / 2}' y='{height - 10}' text-anchor='middle' "
               f"font-family='DejaVu Serif, Times New Roman, serif' font-size='13'>{html.escape(caption)}</text>")
svg.append('</svg>')
open(out, 'w', encoding='utf-8').write('\n'.join(svg) + '\n')
