#!/usr/bin/env bash
set -euo pipefail

repo=${1:-/home/gambi/nix-training}
build() {
  nix build --offline --no-link --print-out-paths "$repo/$1"
}

starter=$(build 00-getting-started)
test "$("$starter/bin/hello")" = 'Hello, world!'
greeting=$(build 03-derivations/00-raw-derivation)
test "$(<"$greeting")" = 'Hello from a derivation!'
hello=$(build 03-derivations/01-gnu-hello)
test "$("$hello/bin/hello" --greeting='Hello, Gambiconf!')" = 'Hello, Gambiconf!'
site=$(build 03-derivations/02-static-site)
grep -F '<h1>Hello, Gambiconf!</h1>' "$site/index.html"

(
  cd "$repo/04-shells/plain-flake-shell"
  # shellcheck disable=SC2016 # Expand these variables inside the development shell.
  nix develop --offline --command bash -c '
    test -z "${CC:-}"
    test "$REPORT_TITLE" = "Gambiconf training"
    bash report.sh
    jq -r -f render.jq site.json
  '
)
nix develop --offline "$repo/03-derivations/01-gnu-hello#hello" \
  --command bash -c 'command -v cc && command -v make'

echo 'Core package and development-shell exercises passed offline.'
