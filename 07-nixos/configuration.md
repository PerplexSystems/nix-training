# NixOS Configuration & Virtual Machines

> A NixOS system is **one declarative configuration** (a module) covering packages, services, users, and boot. You can build it into a QEMU VM and try it without touching your machine.

## A minimal `configuration.nix`
```nix
{ config, pkgs, ... }:
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  users.users.alice = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];      # sudo
    initialPassword = "test";       # demo only! use hashedPassword / SSH keys for real
  };

  environment.systemPackages = with pkgs; [ cowsay lolcat ];

  system.stateVersion = "24.05";    # set once at install; do NOT bump casually
}
```
The file is a **NixOS module**: a function taking `{ config, pkgs, lib, … }` and returning option definitions. See [module-system.md](module-system.md).

## Build & run as a VM
```sh
nix-build '<nixpkgs/nixos>' -A vm \
  -I nixpkgs=channel:nixos-24.05 \
  -I nixos-config=./configuration.nix

QEMU_KERNEL_PARAMS=console=ttyS0 ./result/bin/run-nixos-vm -nographic; reset
# log in as alice/test … `sudo poweroff` to exit (or `sudo pkill qemu` from another terminal)
```
- `<nixpkgs/nixos>` is NixOS's entry point. `-A vm` picks the VM builder, and `-I nixos-config=` supplies your module.
- ⚠️ The VM keeps its state in **`nixos.qcow2`** in the current directory. Delete it after changing the config, or old state (like passwords) persists.

## Desktop VMs
```nix
services.xserver.enable = true;
services.xserver.displayManager.gdm.enable = true;
services.xserver.desktopManager.gnome.enable = true;   # or: programs.sway.enable = true;
```
Run it without `-nographic` to get a window. Sway may need a different display device:
```nix
imports = [ <nixpkgs/nixos/modules/virtualisation/qemu-vm.nix> ];
virtualisation.qemu.options = [ "-device virtio-vga" ];
```
Tip: `nixos-generate-config --dir ./` writes a starter config.

## On a real machine
```sh
sudo nixos-rebuild switch                    # build + activate + make boot default
sudo nixos-rebuild test | boot | build-vm    # variants
sudo nixos-rebuild switch --flake .#myhost   # from a flake's nixosConfigurations.myhost
sudo nixos-rebuild switch --rollback
```
Each rebuild creates a new **system generation**, the same profile mechanism as in [../02-nix-store/profiles-and-gc.md](../02-nix-store/profiles-and-gc.md). Old generations show up in the boot menu.

## See also
- [module-system.md](module-system.md)
- [vm-testing.md](vm-testing.md)
- Options search: <https://search.nixos.org/options>

---
Source: <https://nix.dev/tutorials/nixos/nixos-configuration-on-vm.html>
