# System configuration and VMs

The [complete web lab](web-server/README.md) is the primary example. Its flake exposes `web-lab-x86_64` and `web-lab-aarch64` with `nixpkgs.lib.nixosSystem` and imports `configuration.nix`.

## Build, then activate

From the lab directory, on a matching Linux builder:

```sh
host="web-lab-$(uname -m)"
nix eval ".#nixosConfigurations.$host.config.services.nginx.enable"
nix build ".#nixosConfigurations.$host.config.system.build.toplevel"
```

This builds a system closure without activating it. **Inside the training guest**, use:

```sh
sudo nixos-rebuild switch --offline --flake ".#$host"
sudo nixos-rebuild switch --rollback --flake ".#$host"
```

| Action | Effect |
|---|---|
| `build` | Build only |
| `test` | Activate temporarily without selecting a new boot default |
| `switch` | Activate and select the system generation for future boots |
| `boot` | Select a generation for the next boot, without activating it now |

Rollback selects a previous system configuration; it does not restore arbitrary mutable application data or your working tree.

## Build an interactive VM

The repository root exposes separate VM configurations with QEMU's VM module and the same guest settings:

```sh
nix build .#nixosConfigurations.training-vm.config.system.build.vm --out-link result-vm
QEMU_KERNEL_PARAMS=console=ttyS0 ./result-vm/bin/run-nix-training-vm -nographic
```

On ARM64 Linux use `training-vm-aarch64` and `console=ttyAMA0`. The launcher shares the host store and writes a persistent guest disk in the working directory. It is an instructor exploration tool; the downloadable qcow2 image supplies the standalone store and offline lab workspace.

For the prepared image, follow the root README's `make run` workflow. It works with QEMU on macOS as well as Linux and discards guest changes on exit. Avoid nesting another VM inside the training guest during the timed lab.

The lab's disk module is for the prepared guest's labels and UEFI layout. A real host needs its own hardware, disk and access configuration. Keep `system.stateVersion` at the installed compatibility baseline; update nixpkgs through the lock file.

---
Source: <https://nix.dev/tutorials/nixos/nixos-configuration-on-vm.html>
