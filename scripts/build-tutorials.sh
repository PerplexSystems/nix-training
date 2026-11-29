#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
system=$(nix eval --impure --raw --expr builtins.currentSystem)

build() {
  nix build --no-link "$1"
}

build "$repo/00-getting-started"
build "$repo/03-derivations/00-raw-derivation"
build "$repo/03-derivations/01-gnu-hello#hello"
build "$repo/03-derivations/02-static-site#site"
nix flake check -L "$repo/03-derivations/02-static-site"

(
  cd "$repo/04-shells/plain-flake-shell"
  # shellcheck disable=SC2016 # Expand inside the development shell.
  nix develop --command bash -c 'test "$REPORT_TITLE" = "Gambiconf training"; jq --version'
)
(
  cd "$repo/03-derivations/01-gnu-hello"
  nix develop .#hello --command bash -c 'command -v cc; command -v make'
)
(
  cd "$repo/04-shells/devenv-shell"
  nix develop --no-pure-eval --command report
)

build "$repo/05-flakes/composition/site"
build "$repo/05-flakes/composition"
nix flake check -L "$repo/05-flakes/composition"
nix run "$repo/05-flakes/composition" >/dev/null

build "$repo#checks.$system.treefmt"

if [[ $(uname -s) == Linux ]]; then
  build "$repo/06-nixpkgs/icat#icat"
  host="web-lab-${system%%-linux}"
  build "$repo/07-nixos/web-server#nixosConfigurations.$host.config.system.build.toplevel"
  # The NixOS VM test boots QEMU guests and requires a KVM-capable builder.
  # GitHub's ARM runner provides no KVM, so CI enables this only on x86_64.
  if [[ ${RUN_WEB_VM_TEST:-} == 1 ]]; then
    build "$repo/07-nixos/web-server#checks.$system.web"
  fi
fi

echo 'All native tutorial outputs built successfully.'
