#!/usr/bin/env bash
set -euo pipefail

slides=${1:?slides output directory required}

set -- "$slides"/*.pdf
test "$#" -eq 8

for pdf in "$@"; do
  qpdf --check "$pdf"
done

pdfinfo "$slides/nix-training.pdf" | grep -Eq '^Pages:[[:space:]]+75$'
pdffonts "$slides/nix-training.pdf" | grep -Fq 'Inter'
pdffonts "$slides/nix-training.pdf" | grep -Fq 'JetBrainsMono'

pdftotext "$slides/nix-training.pdf" slides.txt
for heading in \
  '01 - The Nix Language' \
  '02 - The Nix Store' \
  '03 - Derivations' \
  '04 - Development Shells' \
  '05 - Flakes in depth' \
  '06 - Nixpkgs' \
  '07 - NixOS'; do
  grep -Fq "$heading" slides.txt
done
