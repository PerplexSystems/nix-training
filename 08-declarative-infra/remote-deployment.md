# Provisioning Remote Machines over SSH

> Turn *any* running Linux box (a VM, a cloud host, a USB live system) into NixOS in one command. `disko` declares the disk layout, `nixos-anywhere` installs it over SSH, and `nixos-rebuild --target-host` handles later updates.

## Target requirements
- Linux with `kexec`, x86-64 or aarch64, ≥ 1 GB RAM
- reachable over SSH as root (or a sudo user), preferably with key auth; DHCP networking
- the local machine only needs Nix

## 1. Pinned tooling
```sh
nix-shell -p npins
npins init
npins add github nix-community disko
npins add github nix-community nixos-anywhere
```
```nix
# shell.nix
let
  sources = import ./npins;
  pkgs = import sources.nixpkgs {};
in pkgs.mkShell {
  nativeBuildInputs = with pkgs; [ npins nixos-anywhere nixos-rebuild ];
  shellHook = ''
    export NIX_PATH="nixpkgs=${sources.nixpkgs}:nixos-config=$PWD/configuration.nix"
  '';
}
```

## 2. Declarative disk layout (`single-disk-layout.nix`)
```nix
{ ... }: {
  disko.devices.disk.main = {
    type = "disk";
    content = {
      type = "gpt";
      partitions = {
        MBR  = { priority = 0; size = "1M";   type = "EF02"; };                     # BIOS boot
        ESP  = { priority = 1; size = "500M"; type = "EF00";
                 content = { type = "filesystem"; format = "vfat"; mountpoint = "/boot"; }; };
        root = { priority = 2; size = "100%";
                 content = { type = "filesystem"; format = "ext4"; mountpoint = "/"; }; };
      };
    };
  };
}
```
From this spec, disko generates **both** the partitioning script **and** the NixOS `fileSystems` config.

## 3. System config
```nix
{ modulesPath, ... }:
let diskDevice = "/dev/sda"; sources = import ./npins; in   # check with: ssh target lsblk
{
  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")
    (sources.disko + "/module.nix")
    ./single-disk-layout.nix
  ];
  disko.devices.disk.main.device = diskDevice;
  boot.loader.grub = { devices = [ diskDevice ]; efiSupport = true; efiInstallAsRemovable = true; };
  services.openssh.enable = true;
  users.users.root.openssh.authorizedKeys.keys = [ "<your SSH key>" ];
  system.stateVersion = "24.11";
}
```

## 4. Test, deploy, update
```sh
# full install test in a VM
nix-build -E "((import <nixpkgs> {}).nixos [ ./configuration.nix ]).installTest"

# first install: partitions, formats, installs, reboots
toplevel=$(nixos-rebuild build --no-flake)
diskoScript=$(nix-build -E "((import <nixpkgs> {}).nixos [ ./configuration.nix ]).diskoScript")
nixos-anywhere --store-paths "$diskoScript" "$toplevel" root@target-host
#   (password auth: export SSH_PASS=…, then add --env-password)

# later updates: no nixos-anywhere needed
npins update nixpkgs
nixos-rebuild switch --no-flake --target-host root@target-host
```

## See also
- [terraform.md](terraform.md): provisioning the machine itself
- [binary-cache-server.md](binary-cache-server.md)
- [../07-nixos/configuration.md](../07-nixos/configuration.md)

---
Source: <https://nix.dev/tutorials/nixos/provisioning-remote-machines.html>
