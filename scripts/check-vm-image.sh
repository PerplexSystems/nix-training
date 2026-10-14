#!/usr/bin/env bash
set -euo pipefail

image=${1:?Usage: check-vm-image.sh IMAGE.qcow2}
ssh_port=${VM_SSH_PORT:-2222}
boot_timeout=${VM_BOOT_TIMEOUT:-180}
ssh_timeout=${VM_SSH_TIMEOUT:-60}
qemu-img check -f qcow2 "$image"

boot_log=$(mktemp)
qemu_pid=
# shellcheck disable=SC2329 # Invoked by the EXIT trap.
cleanup() {
  if [[ -n "$qemu_pid" ]]; then
    kill "$qemu_pid" 2>/dev/null || true
    wait "$qemu_pid" 2>/dev/null || true
  fi
  rm -f "$boot_log"
}
trap cleanup EXIT

# Keep the SSH forward but prohibit guest access to external download servers.
VM_HEADLESS=1 VM_RESTRICT_NETWORK=on VM_SSH_PORT="$ssh_port" bash scripts/run-vm.sh "$image" \
  >"$boot_log" 2>&1 &
qemu_pid=$!

for ((attempt = 0; attempt < boot_timeout; attempt++)); do
  if grep -q 'nix-training login:' "$boot_log"; then
    echo "VM reached the serial login prompt."
    break
  fi
  if ! kill -0 "$qemu_pid" 2>/dev/null; then
    cat "$boot_log"
    echo "QEMU exited before the login prompt." >&2
    exit 1
  fi
  sleep 1
done

if ! grep -q 'nix-training login:' "$boot_log"; then
  cat "$boot_log"
  echo "VM did not reach the login prompt within ${boot_timeout} seconds." >&2
  exit 1
fi

for ((attempt = 0; attempt < ssh_timeout; attempt++)); do
  if ssh_output=$(SSHPASS=gambi sshpass -e ssh \
    -F /dev/null \
    -o BatchMode=no \
    -o PreferredAuthentications=password \
    -o PubkeyAuthentication=no \
    -o StrictHostKeyChecking=no \
    -o UserKnownHostsFile=/dev/null \
    -o ConnectTimeout=2 \
    -p "$ssh_port" \
    gambi@127.0.0.1 'id -un && id -nG && printf "gambi\n" | sudo -S -p "" id -u && nix config show experimental-features' 2>/dev/null); then
    ssh_user=${ssh_output%%$'\n'*}
    ssh_rest=${ssh_output#*$'\n'}
    ssh_groups=${ssh_rest%%$'\n'*}
    ssh_rest=${ssh_rest#*$'\n'}
    ssh_uid=${ssh_rest%%$'\n'*}
    ssh_features=${ssh_rest#*$'\n'}
    if [[ $ssh_user == gambi ]] && [[ " $ssh_groups " == *" wheel "* ]] && [[ $ssh_uid == 0 ]] &&
      [[ " $ssh_features " == *" nix-command "* ]] && [[ " $ssh_features " == *" flakes "* ]]; then
      echo "SSH password login, sudo access, and Nix flakes succeeded."
      SSHPASS=gambi sshpass -e ssh \
        -F /dev/null \
        -o PreferredAuthentications=password \
        -o PubkeyAuthentication=no \
        -o StrictHostKeyChecking=no \
        -o UserKnownHostsFile=/dev/null \
        -p "$ssh_port" \
        gambi@127.0.0.1 \
        'bash ~/nix-training/scripts/check-workshop.sh && printf "gambi\n" | sudo -S -p "" bash /home/gambi/nix-training/scripts/check-web-lab.sh' || {
          status=$?
          echo "Offline workshop or web rollback checks failed (SSH exit $status). VM console log:" >&2
          cat "$boot_log" >&2
          exit "$status"
        }
      echo "Offline workshop and web rollback checks succeeded."
      exit 0
    fi
    echo "SSH login returned unexpected user, groups, sudo access, or Nix features: $ssh_output" >&2
    exit 1
  fi
  if ! kill -0 "$qemu_pid" 2>/dev/null; then
    cat "$boot_log"
    echo "QEMU exited before SSH login succeeded." >&2
    exit 1
  fi
  sleep 1
done

cat "$boot_log"
echo "SSH password login did not succeed within ${ssh_timeout} seconds." >&2
exit 1
