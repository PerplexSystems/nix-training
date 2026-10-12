#!/usr/bin/env bash
set -euo pipefail

image=${1:?Usage: run-vm.sh IMAGE.qcow2}
arch=${VM_ARCH:-$(uname -m)}
ssh_port=${VM_SSH_PORT:-2222}
memory=${VM_MEMORY:-1024}

case "$arch" in
  arm64 | aarch64) arch=aarch64 ;;
  amd64 | x86_64) arch=x86_64 ;;
  *) echo "Unsupported VM architecture: $arch" >&2; exit 1 ;;
esac

case "$(uname -s)" in
  Darwin) accel=hvf:tcg; arm_cpu=host ;;
  Linux) accel=kvm:tcg; arm_cpu=max ;;
  *) echo "QEMU launch supports Linux and macOS." >&2; exit 1 ;;
esac

qemu_args=(
  -m "$memory"
  -nic "user,hostfwd=tcp:127.0.0.1:${ssh_port}-:22"
  -drive "file=$image,format=qcow2,if=virtio,snapshot=on"
)

if [[ $arch == aarch64 ]]; then
  qemu_args+=(
    -machine "virt,accel=$accel"
    -cpu "$arm_cpu"
    -bios "${VM_FIRMWARE:-edk2-aarch64-code.fd}"
  )
  qemu=qemu-system-aarch64
else
  qemu_args+=(
    -machine "accel=$accel"
    -bios "${VM_FIRMWARE:-edk2-x86_64-code.fd}"
  )
  qemu=qemu-system-x86_64
fi

if [[ ${VM_HEADLESS:-0} == 1 ]]; then
  qemu_args+=(-display none -monitor none -serial stdio -no-reboot)
else
  qemu_args+=(-nographic -monitor none)
fi

exec "$qemu" "${qemu_args[@]}"
