#!/bin/bash
# Run GDEL on the monograph's sample program (Annex I) and compare the
# generated program with the 1992 output printed in Annex II.
set -e
cd "$(dirname "$0")"
[ -x build/gdel ] || ./build.sh
mkdir -p run
cp teste/EXEMPLO.COB run/
(cd run && echo EXEMPLO | ../build/gdel > /dev/null)
if diff <(tr -d '\r' < run/EXEMPLO.PRG | sed 's/ *$//') <(sed 's/ *$//' teste/ESPERADO.PRG) > /dev/null; then
    echo "EXEMPLO.PRG: identical to the 1992 output (Annex II)"
else
    echo "EXEMPLO.PRG: DIFFERS from the 1992 output"; exit 1
fi
echo "EXEMPLO.DGM written to run/ (compare with teste/ESPERADO.DGM; see README)"
