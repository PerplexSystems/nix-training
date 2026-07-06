# 07 · NixOS

**NixOS** is a Linux distribution where the *entire system* (packages, `/etc`, services, users, bootloader) is built from one declarative Nix configuration. Every change is a new generation, so upgrades are atomic and rollbacks are one command (or one boot-menu entry) away.

**Prerequisites:** [06 · Nixpkgs](../06-nixpkgs/README.md); [05 · Flakes](../05-flakes/README.md) is recommended

## Reading order
1. [configuration.md](configuration.md): `configuration.nix`, building and running it as a QEMU VM, `nixos-rebuild`
2. [module-system.md](module-system.md): options, types, merging, `mkIf`, submodules (the engine behind NixOS)
3. [vm-testing.md](vm-testing.md): multi-machine integration tests with `runNixOSTest`

## Flake-based system (preview)
```nix
{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.05";
  outputs = { nixpkgs, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [ ./configuration.nix ];
    };
  };
}
```
```sh
nixos-rebuild build-vm --flake .#myhost && ./result/bin/run-myhost-vm
```

**Next:** [08 · Declarative Infrastructure](../08-declarative-infra/README.md): deploy these configurations to real machines.

---
Sources:
- <https://nix.dev/tutorials/nixos/nixos-configuration-on-vm.html>
- <https://nix.dev/tutorials/module-system/deep-dive.html>
- <https://nix.dev/tutorials/nixos/integration-testing-using-virtual-machines.html>
