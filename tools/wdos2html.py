"""Convert a Microsoft Word for DOS (5.x) .DOC file to HTML and plain text.

Usage: python3 -I wdos2html.py INPUT.DOC OUT.html OUT.txt

Keeps: paragraphs, heading levels 1-3, bold/italic/underline, line breaks,
page breaks, tabs. Hidden text is dropped; ".G." picture links become a
placeholder naming the picture file.
"""
import html
import re
import struct
import sys

src, out_html, out_txt = sys.argv[1:4]
d = open(src, 'rb').read()
if struct.unpack('<H', d[0:2])[0] not in (0xBE31, 0xBE32):
    sys.exit('not a Word for DOS file')

fcMac = struct.unpack('<I', d[14:18])[0]
pnChar = (fcMac + 127) // 128
pnPara, pnFntb = struct.unpack('<HH', d[18:22])


def fods(pn_from, pn_to):
    """Formatting runs: (fcFirst, fcLim, prop bytes)."""
    runs = []
    for pn in range(pn_from, pn_to):
        pg = d[pn * 128:(pn + 1) * 128]
        prev = struct.unpack('<I', pg[0:4])[0]
        for k in range(pg[127]):
            fcLim, bfprop = struct.unpack('<IH', pg[4 + 6 * k:10 + 6 * k])
            prop = b'' if bfprop == 0xFFFF else pg[4 + bfprop + 1:4 + bfprop + 1 + pg[4 + bfprop]]
            runs.append((prev, fcLim, prop))
            prev = fcLim
    return runs


chp_runs = fods(pnChar, pnPara)
pap_runs = fods(pnPara, pnFntb)


def chp_at(fc):
    for a, b, p in chp_runs:
        if a <= fc < b:
            return p
    return b''


def char_style(prop):
    b0 = prop[0] if len(prop) > 0 else 0x01
    b3 = prop[3] if len(prop) > 3 else 0
    return {
        'bold': bool(b0 & 0x02),
        'italic': bool(b0 & 0x04),
        'underline': bool(b3 & 0x01),
        'hidden': bool(b3 & 0x80),
    }


def decode(raw):
    return (raw.decode('cp850')
            .replace('\x1f', '')        # optional hyphen
            .replace('\x01', ''))       # page-number field

html_parts, txt_parts = [], []
page_break_pending = False

for a, b, pprop in pap_runs:
    a, b = max(a, 128), min(b, fcMac)
    if a >= b:
        continue
    raw = d[a:b]
    level = pprop[3] if len(pprop) > 3 and pprop[3] in (1, 2, 3) else 0

    # Split the paragraph into character-format runs
    spans, plain = [], []
    fc = a
    while fc < b:
        prop = chp_at(fc)
        end = next((cb for ca, cb, _ in chp_runs if ca <= fc < cb), b)
        end = min(end, b)
        st = char_style(prop)
        text = decode(d[fc:end])
        fc = end
        if st['hidden']:
            continue
        spans.append((st, text))
        plain.append(text)

    text_plain = ''.join(plain)
    # Picture link paragraph: ".G." (hidden) + "FILE.SCR;w;h;Capture"
    m = re.match(r'^([A-Z0-9_]+\.[A-Z0-9]{1,3});[^;]*;[^;]*;\w+', text_plain)
    if raw.startswith(b'.G.') and m:
        label = f'[Figura: {m.group(1)}]'
        html_parts.append(f'<p class="fig"><i>{html.escape(label)}</i></p>')
        txt_parts.append(label + '\n')
        continue

    # Page breaks (\x0c) may sit at the start or end of a paragraph
    if '\x0c' in text_plain:
        page_break_pending = True
    body_html = ''
    for st, t in spans:
        t = t.replace('\x0c', '').replace('\r\n', '').replace('\r', '').replace('\n', '')
        if not t:
            continue
        h = html.escape(t).replace('\x0b', '<br>').replace('\t', '&emsp;').replace('\xa0', '&nbsp;')
        if st['underline']:
            h = f'<u>{h}</u>'
        if st['italic']:
            h = f'<i>{h}</i>'
        if st['bold']:
            h = f'<b>{h}</b>'
        body_html += h
    t_txt = (text_plain.replace('\x0c', '').replace('\r\n', '').replace('\x0b', '\n')
             .replace('\xa0', ' '))
    if not body_html.strip() and not t_txt.strip():
        if '\x0c' in text_plain:
            txt_parts.append('\f')
        else:
            html_parts.append('<p>&nbsp;</p>')
            txt_parts.append('\n')
        continue
    style = ' style="page-break-before: always"' if page_break_pending else ''
    if page_break_pending:
        txt_parts.append('\f')
    page_break_pending = False
    tag = f'h{level}' if level else 'p'
    html_parts.append(f'<{tag}{style}>{body_html}</{tag}>')
    txt_parts.append(t_txt + '\n')

doc = ('<!DOCTYPE html><html lang="pt-BR"><head><meta charset="utf-8">'
       '<title>MONOG</title><style>body{font-family:"Times New Roman",serif;}'
       'p{text-align:justify;margin:0 0 0.4em 0;} .fig{text-align:center;color:#555;}</style>'
       '</head><body>\n' + '\n'.join(html_parts) + '\n</body></html>\n')
open(out_html, 'w', encoding='utf-8').write(doc)
open(out_txt, 'w', encoding='utf-8').write(''.join(txt_parts))
print(f'paragraphs={len(pap_runs)} html_blocks={len(html_parts)} '
      f'headings={sum(1 for p in html_parts if p.startswith("<h"))} '
      f'figures={sum(1 for p in html_parts if "fig" in p[:20])}')
