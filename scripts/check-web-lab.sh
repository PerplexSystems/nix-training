#!/usr/bin/env bash
set -euo pipefail

test "$(id -u)" = 0
test "$(uname -n)" = nix-training
repo=${1:-/home/gambi/nix-training}
lab="$repo/07-nixos/web-server"
host="web-lab-$(uname -m)"
backup=$(mktemp)
cp "$lab/site.json" "$backup"
restore_fixture() {
  cp "$backup" "$lab/site.json"
  rm -f "$backup" "$lab/site.json.tmp"
}
trap restore_fixture EXIT

nixos-rebuild switch --offline --flake "$lab#$host"
version_one=$(readlink /run/current-system)
curl --fail --silent http://localhost/ | grep -F '<h1>Hello, Gambiconf!</h1>'

jq '.title = "Version two"' "$lab/site.json" > "$lab/site.json.tmp"
mv "$lab/site.json.tmp" "$lab/site.json"
nixos-rebuild switch --offline --flake "$lab#$host"
test "$(readlink /run/current-system)" != "$version_one"
curl --fail --silent http://localhost/ | grep -F '<h1>Version two</h1>'

nixos-rebuild switch --rollback --flake "$lab#$host"
test "$(readlink /run/current-system)" = "$version_one"
curl --fail --silent http://localhost/ | grep -F '<h1>Hello, Gambiconf!</h1>'
test "$(jq -r .title "$lab/site.json")" = 'Version two'
echo 'Web lab switched twice and rolled back successfully.'
