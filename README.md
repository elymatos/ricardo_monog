# GDEL: Geração de Diagramas de Estrutura Lógica (1992), recovered

This repository holds a recovery of a 1992 undergraduate monograph and of
the program it describes:

- **Title:** *Geração de Diagramas de Estrutura Lógica: Uma Ferramenta de
  Suporte à Documentação de Sistemas*
- **Author:** Ricardo da Silva Matos
- **Advisor:** Prof. Raul Fonseca Neto
- **Institution:** Universidade Federal de Juiz de Fora (UFJF), Instituto de
  Ciências Exatas, Bacharelado em Matemática, Informática; March 1992

GDEL reads a COBOL program and finds how its paragraphs call each other
(`PERFORM`, `IF`/`ELSE`, loops). It writes two files: a restructured
program, with paragraphs renamed by level (`A`, `B1`, `C11`, …), renumbered
and with unreachable code removed; and a logical structure diagram drawn
in text characters.

Everything came from one file, `MONOG.ZIP`, written by PKZIP 1.x on MS-DOS
in 1992. It is kept unchanged in [`original/`](original/).

## Repository layout

| Path | Contents |
|---|---|
| `original/MONOG.ZIP` | the archive as found (damaged, see below) |
| `*.PAS`, `*.DOC`, `*.STL`, … (root) | the 21 files extracted from the archive, with their 1991–92 dates |
| `MONOG.docx`, `MONOG.odt`, `MONOG.txt` | the monograph converted from Word for DOS |
| `gdel/src/` | the complete GDEL source, 9 modules, as on DOS (CP850, CRLF) |
| `gdel/teste/` | the sample COBOL program and the 1992 outputs from the monograph |
| `gdel/run/` | outputs of the rebuilt program on the sample |
| `gdel/build.sh`, `gdel/test.sh` | build with Free Pascal; run the sample and compare |
| `figuras/` | the recovered chart, the redrawn symbol figures, the sample diagram as an image, and their tools |
| `tools/wdos2html.py` | Word for DOS → HTML/text converter |

## 1. The damaged archive

`unzip -t` reports errors because about 8 KB in the middle of the file, from
byte ~99,300 to ~107,700, has been replaced by unrelated data. The archive's
central directory, at the end, is intact and still lists all 37 files, but
the local headers and data of 16 of them are gone. No copy of the missing
data exists elsewhere in the file. The pattern matches the bad-sector or
cross-linked-cluster damage common on DOS floppies (an inference).

The compression method, PKZIP 1.x *Imploding*, is not the problem: Info-ZIP
`unzip` 6.0 still decompresses it.

**Recovered and verified by CRC (20 files):** `MONOG.DOC` (the monograph,
Word for DOS, 295 KB), `TESTE.DOC`, `MONOG.STL`, `NORMAL.GLS`, `MONOG.GLS`,
`MONOG.CMP`, `ALTERA.PAS`, `ANALISE.PAS`, `ARQUIVOS.PAS`, `BUSCA.PAS`,
`BUSCA1.PAS`, `DIAGRAM.PAS`, `DISTRIB.PAS`, `ESTRUT.PAS`, `GDEL.PAS`,
`GDEL1.PAS`, `OUT.PAS`, `TIPOS.PAS`, `LISTADJ.CHT`, `TEMP.BSW`.

**Recovered but damaged (1):** `PROJ.BSW`. Its end lies in the damaged area,
and it fails its CRC check.

**Lost (16):** `SUPORTE.PAS`, `PROJETO.CMP`, `PROJETO.DOC`, `PROJETO.STL`, and
the `SIMBCOM`, `SIMBCON`, `SIMBITE`, `SIMBMOD`, `SIMBSEL` and `SIMBSEQ`
`.CHT`/`.SCR` pairs.

## 2. The monograph text

LibreOffice cannot open Word for DOS 5 files. `tools/wdos2html.py` reads
the format directly:

- The text runs from byte 128 to the offset in the header (`fcMac`), in code
  page CP850.
- Character formatting comes from 128-byte pages after the text. In the first
  property byte, bit `0x02` is bold and bit `0x04` is italic; in the fourth,
  `0x01` is underline and `0x80` hidden.
- Paragraph formatting follows. Its fourth byte holds the heading level
  (1–3, or `0x80` for body text).
- Special characters: `0x0C` page break, `0x0B` line break, `0x1F` optional
  hyphen, `0xFF` non-breaking space.
- Hidden `.G.` paragraphs are links to picture files (`FILE.SCR;width;height`).
  They become `[Figura: FILE.SCR]` placeholders.

```
python3 tools/wdos2html.py MONOG.DOC MONOG.html MONOG.txt
soffice --headless --infilter="HTML (StarWriter)" --convert-to docx MONOG.html
```

The output keeps all the text, headings, bold, italic, underline and page
breaks. It does not keep the fonts, margins or centring, which live in the
style sheet `MONOG.STL`. As in the original file, the title page and table of
contents come after the bibliography.

## 3. The program

### Recovering the missing module

Eight of GDEL's nine modules came out of the archive intact. The ninth,
`SUPORTE.PAS`, was lost, but Annex IV of the monograph prints the complete
source of all modules. `gdel/src/SUPORTE.PAS` was extracted from that
listing and converted back to the DOS format of the other files.

To check that the printed listing can be trusted, the other eight modules
were compared with their printed versions. They agree, apart from blank
lines, one `;` missing from the printout, and the printed `ANALISE` stopping
23 lines early (the file in the archive is complete).

### Building

GDEL is plain text-mode Turbo Pascal: no graphics, no assembly, only the
`Crt` unit. Free Pascal compiles it in Turbo Pascal mode (`-Mtp`) **without
changing a single line**:

```
cd gdel
./build.sh        # converts src/ into build/ and compiles build/gdel
./test.sh         # runs the sample and compares it with the 1992 output
```

Tested with Free Pascal 3.2.2 on Linux x86-64.

### Verification

The monograph includes a sample COBOL program (Annex I) and the output GDEL
produced from it in 1992 (Annex II), both extracted into `gdel/teste/`.

- **Restructured program** (`EXEMPLO.PRG`, 119 lines): **identical** to the 1992
  output.
- **Diagram** (`EXEMPLO.DGM`): same nodes, links and labels, but wider. The
  source uses `DIST_DIAG = 8` (columns between nodes; `TIPOS.PAS`, line 30).
  With `DIST_DIAG = 5` the output matches the printout except 5 lines, where
  two labels 5–6 characters long touch (`CNT02CNT03`) and the printout has a
  space between them. The printout was most likely made with 5 and touched up
  by hand. The source is kept as it was, with 8.

### Usage

Put `NAME.COB` in a folder, run `gdel` there and type `NAME` when it asks.
It writes `NAME.PRG` and `NAME.DGM`. The COBOL must be in fixed format, with
code from column 8, and the parser only knows the statements it was written
for in 1992.

## 4. Figures

### `LISTADJ.CHT`: recovered

The chart file format is not documented. Its structure was decoded from the
file: word 0 is the grid width (120), then a stream of 16-bit cells where
`0x80nn` skips *nn* cells and `0x02xx`/`0x03xx` are line-drawing pieces
(corners, edges, box dividers, arrow origin, shaft and head).
`figuras/cht2svg.py` renders it as Unicode text and SVG. The figure shows an
adjacency list (chapter 3): vertex boxes whose pointer field links to the
successor elements. The file has no text; any labels were typed in Word.

```
python3 figuras/cht2svg.py LISTADJ.CHT LISTADJ.txt LISTADJ.svg
```

### Symbol figures: redrawn

The six figures of section 1.5.4 (the DI method's notation) were lost with
both their screen captures (`.SCR`) and their chart sources (`.CHT`). Four
were redrawn in `figuras/simbolos/`, in the notation GDEL itself uses:

| Figure | Meaning |
|---|---|
| `SIMBSEQ` | sequence: children hang from a bar under the caller, in execution order |
| `SIMBITE` | iteration: the link carries the iteration label (`I01`) |
| `SIMBSEL` | selection: condition `Snn`; true branch on the left, false on the right; a branch with several calls goes through an intermediate node (`SnnV` or `SnnF`) |
| `SIMBCON` | connector: a procedure called from several places is drawn once, under a connector `CNTnn` |

The rules were checked against the sample program and its output. These are
**reconstructions, not the original drawings**: the shapes and colours are new.
`SIMBMOD` (external module) and `SIMBCOM` (comment) were not redrawn, because
nothing survives to show what they looked like.

### Structure diagrams as images

`figuras/dgm2svg.py` turns any `.DGM` produced by GDEL into an SVG figure:
procedures in rectangles, conditions in hexagons, connectors in ovals,
iterations in red italics. The symbol figures above are small `.DGM` files
rendered with it, and `figuras/EXEMPLO-DGM.png` is the sample program's
diagram.

```
python3 figuras/dgm2svg.py gdel/run/EXEMPLO.DGM EXEMPLO.svg [--caption "text"]
rsvg-convert -z 2 EXEMPLO.svg -o EXEMPLO.png
```
