#!/usr/bin/env bash
set -u
HERE=$(dirname "$(readlink -f "$0")")
SS="$HERE/seed-spacing"
fails=0

# 1. Carrot, 10 m² → 30×5 cm = 67 plants/m² × 10 = 666 plants.
out=$("$SS" --crop carrot --area 10)
if echo "$out" | grep -q "total plants      667"; then
  echo "ok: carrot 10m^2 = ~667 plants"
else
  echo "FAIL: carrot 10m^2 expected ~667 plants, got:" >&2
  echo "$out" >&2
  fails=$((fails + 1))
fi

# 2. Custom spacing 30×30 cm, 9 m² → 1111 plants/m²... wait, 30*30=900cm² → 11.1/m² × 9 = 100.
out=$("$SS" --row 30 --in-row 30 --area 9)
if echo "$out" | grep -q "total plants      100"; then
  echo "ok: 30x30 custom 9m^2 = 100 plants"
else
  echo "FAIL: custom 30x30 expected 100, got:" >&2
  echo "$out" >&2
  fails=$((fails + 1))
fi

# 3. Seeds-per-hole multiplies seeds total.
out=$("$SS" --row 30 --in-row 30 --area 9 --seeds-per-hole 3)
if echo "$out" | grep -q "seeds (sph 3)     300"; then
  echo "ok: sph=3 yields 300 seeds for 100 plants"
else
  echo "FAIL: sph=3 expected 300 seeds, got:" >&2
  echo "$out" >&2
  fails=$((fails + 1))
fi

# 4. Unknown crop returns non-zero.
if "$SS" --crop unicorn --area 5 >/dev/null 2>&1; then
  echo "FAIL: unknown crop should error" >&2
  fails=$((fails + 1))
else
  echo "ok: unknown crop errors out"
fi

# 5. Missing args returns non-zero.
if "$SS" --row 30 >/dev/null 2>&1; then
  echo "FAIL: missing args should error" >&2
  fails=$((fails + 1))
else
  echo "ok: missing args errors out"
fi

# 6. --list works.
if "$SS" --list | grep -q "carrot"; then
  echo "ok: --list shows carrot"
else
  echo "FAIL: --list missing carrot" >&2
  fails=$((fails + 1))
fi

if [ "$fails" -gt 0 ]; then
  echo
  echo "$fails test(s) failed" >&2
  exit 1
fi

echo
echo "all good"
