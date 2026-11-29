#!/usr/bin/env bash
set -euo pipefail

repo=${1:-/home/gambi/nix-training}
build() {
  nix build --offline --no-link --print-out-paths "$repo/$1"
}

starter=$(build 00-getting-started)
test "$("$starter/bin/hello")" = 'Hello, world!'
# shellcheck disable=SC2016 # This is a Nix expression, not shell interpolation.
nix eval --json --expr 'let f = { greeting, audience ? "world" }: "${greeting}, ${audience}!"; in f { greeting = "Hello"; audience = "Nix"; }' \
  | grep -F '"Hello, Nix!"'
nix path-info --recursive "$starter" >/dev/null
greeting=$(build 03-derivations/00-raw-derivation)
test "$(<"$greeting")" = 'Hello from a derivation!'

(
  cd "$repo/03-derivations/00-raw-derivation"
  cp greeting.nix greeting.nix.workshop-backup
  trap 'mv greeting.nix.workshop-backup greeting.nix' EXIT
  sed -i 's/Hello from a derivation!/Hello from an offline edit!/' greeting.nix
  changed_greeting=$(nix build --offline --no-link --print-out-paths)
  test "$(<"$changed_greeting")" = 'Hello from an offline edit!'
)

hello=$(build 03-derivations/01-gnu-hello)
test "$("$hello/bin/hello" --greeting='Hello, Gambiconf!')" = 'Hello, Gambiconf!'

(
  cd "$repo/03-derivations/01-gnu-hello"
  cp hello.nix hello.nix.workshop-backup
  trap 'mv hello.nix.workshop-backup hello.nix; rm -f failed-build.log' EXIT
  sed -i '/doCheck = true;/a\  postCheck = "echo Deliberate workshop failure >&2; false";' hello.nix
  if nix build --offline --no-link -L >failed-build.log 2>&1; then
    echo 'The deliberate Hello check unexpectedly passed.' >&2
    exit 1
  fi
  grep -F 'Deliberate workshop failure' failed-build.log
)

(
  # The callPackage refactor in 06-nixpkgs/packaging.md must keep the same derivation.
  cd "$repo/03-derivations/01-gnu-hello"
  cp flake.nix flake.nix.workshop-backup
  trap 'mv flake.nix.workshop-backup flake.nix' EXIT
  before=$(nix path-info --offline --derivation .#hello)
  sed -i '/hello = import \.\/hello\.nix {/,/};/c\          hello = pkgs.callPackage ./hello.nix { };' flake.nix
  grep -F 'hello = pkgs.callPackage ./hello.nix { };' flake.nix
  if grep -F 'import ./hello.nix' flake.nix; then exit 1; fi
  after=$(nix path-info --offline --derivation .#hello)
  test "$before" = "$after"
)

site=$(build 03-derivations/02-static-site)
grep -F '<h1>Hello, Gambiconf!</h1>' "$site/index.html"

(
  cd "$repo/03-derivations/02-static-site"
  cp site.json site.json.workshop-backup
  trap 'mv site.json.workshop-backup site.json' EXIT
  sed -i 's/Hello, Gambiconf!/Offline package edit/' site.json
  changed_site=$(nix build --offline --no-link --print-out-paths)
  grep -F '<h1>Offline package edit</h1>' "$changed_site/index.html"
)

(
  cd "$repo/03-derivations/02-static-site"
  nix flake check --offline -L
)

(
  cd "$repo/05-flakes/composition"
  nix flake check --offline -L
  nix run --offline | grep -F '<h1>Hello, Gambiconf!</h1>'
)

icat=$(build 06-nixpkgs/icat)
test -x "$icat/bin/icat"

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

echo 'Core and optional package, check, and development-shell exercises passed offline.'
