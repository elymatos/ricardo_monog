"""Render a 1992 DOS .CHT line-drawing chart as Unicode text and SVG.

Format (reverse-engineered from LISTADJ.CHT):
  word 0 = grid width, word 1 = ?, then a stream of 16-bit cells:
  0x8000|n  -> skip n cells (blank)
  0x03xx / 0x02xx -> line-drawing piece (see PIECES)
Usage: python3 -I cht2svg.py FILE.CHT OUT.txt OUT.svg
"""
import struct
import sys
from collections import defaultdict

src, out_txt, out_svg = sys.argv[1:4]
d = open(src, 'rb').read()
w = struct.unpack('<%dH' % (len(d) // 2), d[:len(d) // 2 * 2])
W = w[0]

# code -> (unicode char, set of edges it connects: n e s w, arrowhead?)
PIECES = {
    0x324: ('┌', 'es'), 0x325: ('┐', 'sw'), 0x326: ('└', 'ne'), 0x327: ('┘', 'nw'),
    0x320: ('─', 'ew'), 0x321: ('─', 'ew'),
    0x322: ('│', 'ns'), 0x323: ('│', 'ns'),
    0x230: ('│', 'ns'),               # divider inside a box
    0x231: ('─', 'ew'),               # arrow shaft
    0x227: ('●', 'nse'),              # arrow origin, on the divider
    0x23d: ('►', 'w'),                # arrow head
}

cells = {}
pos = 0
for x in w[2:]:
    if x & 0x8000:
        pos += x & 0x7FFF
    else:
        cells[(pos // W, pos % W)] = x
        pos += 1

rows = sorted({r for r, _ in cells})
r0, r1 = rows[0], rows[-1]
c0 = min(c for _, c in cells)
c1 = max(c for _, c in cells)

# Box tops/bottoms crossing a divider become junctions
def char_at(r, c):
    x = cells.get((r, c))
    if x is None:
        return ' '
    if x == 0x230:
        up, down = cells.get((r - 1, c)), cells.get((r + 1, c))
        if up in (0x320, None) or up not in (0x230,) and up is not None and up != 0x230:
            if up is None or up not in (0x230,):
                pass
    ch = PIECES.get(x, ('?', ''))[0]
    if x == 0x230:
        left = cells.get((r, c - 1))
        if left in (0x320,):
            return '┬'
        if left in (0x321,):
            return '┴'
        if left == 0x227 or cells.get((r, c + 1)) == 0x231:
            return '├'
    return ch

lines = []
for r in range(r0, r1 + 1):
    lines.append(''.join(char_at(r, c) for c in range(c0, c1 + 1)).rstrip())
open(out_txt, 'w', encoding='utf-8').write('\n'.join(lines) + '\n')

# SVG: each cell is CW x CH; draw strokes from cell centre to its edges
CW, CH, M = 10, 20, 10
svg = []
width = (c1 - c0 + 1) * CW + 2 * M
height = (r1 - r0 + 1) * CH + 2 * M
svg.append(f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
           f'viewBox="0 0 {width} {height}"><rect width="100%" height="100%" fill="white"/>'
           '<g stroke="black" stroke-width="1.6" stroke-linecap="square" fill="none">')
for (r, c), x in cells.items():
    cx = M + (c - c0) * CW + CW / 2
    cy = M + (r - r0) * CH + CH / 2
    edges = PIECES.get(x, ('', ''))[1]
    if x == 0x230:
        # a divider stops at the box's top and bottom edges
        vert = (0x230, 0x227, 0x322, 0x323)
        edges = ('n' if cells.get((r - 1, c)) in vert else '') + \
                ('s' if cells.get((r + 1, c)) in vert else '')
        if cells.get((r, c - 1)) in (0x320, 0x321):
            edges += 'ew'
    if x == 0x231 and cells.get((r - 1, c)) in (0x322, 0x323) and cells.get((r + 1, c)) in (0x322, 0x323):
        edges = edges + 'ns'   # arrow crosses a box wall
    # top/bottom box edges sit on the cell's vertical centre
    for e in edges:
        if e == 'n': svg.append(f'<line x1="{cx}" y1="{cy}" x2="{cx}" y2="{cy - CH / 2}"/>')
        if e == 's': svg.append(f'<line x1="{cx}" y1="{cy}" x2="{cx}" y2="{cy + CH / 2}"/>')
        if e == 'e': svg.append(f'<line x1="{cx}" y1="{cy}" x2="{cx + CW / 2}" y2="{cy}"/>')
        if e == 'w': svg.append(f'<line x1="{cx}" y1="{cy}" x2="{cx - CW / 2}" y2="{cy}"/>')
    if x == 0x227:
        svg.append(f'<circle cx="{cx}" cy="{cy}" r="2.5" fill="black"/>')
    if x == 0x23d:
        svg.append(f'<polygon points="{cx - CW/2},{cy - 5} {cx + CW/2},{cy} {cx - CW/2},{cy + 5}" fill="black"/>')
svg.append('</g></svg>')
open(out_svg, 'w').write('\n'.join(svg) + '\n')
print(f'grid {W} wide, rows {r0}-{r1}, cols {c0}-{c1}, cells {len(cells)}')
