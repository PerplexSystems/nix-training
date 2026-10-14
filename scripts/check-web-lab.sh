#!/usr/bin/env bash
set -Eeuo pipefail

script_dir=$(dirname "${BASH_SOURCE[0]}")
# shellcheck source=scripts/lib/wait-for-http.sh
source "$script_dir/lib/wait-for-http.sh"

phase='initializing the web lab'
# shellcheck disable=SC2329 # Invoked by the ERR trap.
report_failure() {
  local status=$1 line=$2 command=$3
  trap - ERR
  printf 'Web lab failed while %s (line %s, exit %s): %s\n' "$phase" "$line" "$status" "$command" >&2
  echo 'Current system:' >&2
  readlink /run/current-system >&2 || true
  systemctl status nginx.service --no-pager --full >&2 || true
  journalctl -b -u nginx.service -n 80 --no-pager >&2 || true
  exit "$status"
}
trap 'report_failure "$?" "$LINENO" "$BASH_COMMAND"' ERR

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

phase='switching to version one'
printf 'Web lab: %s\n' "$phase"
nixos-rebuild switch --offline --flake "$lab#$host"
phase='checking version one'
version_one=$(readlink /run/current-system)
wait_for_http http://localhost/ '<h1>Hello, Gambiconf!</h1>' "${WEB_READY_TIMEOUT:-120}"

phase='preparing version two'
jq '.title = "Version two"' "$lab/site.json" > "$lab/site.json.tmp"
mv "$lab/site.json.tmp" "$lab/site.json"
phase='switching to version two'
printf 'Web lab: %s\n' "$phase"
nixos-rebuild switch --offline --flake "$lab#$host"
phase='checking version two'
test "$(readlink /run/current-system)" != "$version_one"
wait_for_http http://localhost/ '<h1>Version two</h1>' "${WEB_READY_TIMEOUT:-120}"

phase='rolling back to version one'
printf 'Web lab: %s\n' "$phase"
nixos-rebuild switch --rollback --flake "$lab#$host"
phase='checking rollback'
test "$(readlink /run/current-system)" = "$version_one"
wait_for_http http://localhost/ '<h1>Hello, Gambiconf!</h1>' "${WEB_READY_TIMEOUT:-120}"
test "$(jq -r .title "$lab/site.json")" = 'Version two'
echo 'Web lab switched twice and rolled back successfully.'
