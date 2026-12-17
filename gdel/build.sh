#!/bin/sh
# Build GDEL (1992 Turbo Pascal) with Free Pascal on Linux.
# The original sources in src/ are kept as they were on DOS: upper-case
# names, CP850 encoding, CRLF line ends. They are converted into build/
# (lower-case names, UTF-8, LF), which is what FPC on Linux expects.
set -e
cd "$(dirname "$0")"
mkdir -p build
for f in src/*.PAS; do
    b=$(basename "$f" .PAS | tr 'A-Z' 'a-z')
    iconv -f cp850 -t utf-8 "$f" | tr -d '\r' > "build/$b.pas"
done
cd build
fpc -Mtp -FE. gdel.pas
echo "Built: $(pwd)/gdel"
