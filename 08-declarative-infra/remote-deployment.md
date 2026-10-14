# Provisioning Remote Machines over SSH

> Turn *any* running Linux box (a VM, a cloud host, a USB live system) into NixOS in one command. `disko` declares the disk layout, `nixos-anywhere` installs it over SSH, and `nixos-rebuild --target-host` handles later updates.

## Target requirements
- Linux with `kexec`, x86-64 or aarch64, ≥ 1 GB RAM
- reachable over SSH as root (or a sudo user), preferably with key auth; DHCP networking
- the local machine only needs Nix

## 1. Pinned tooling

Extend a copy of the starter flake, keeping its nixpkgs lock. Add disko as an input and expose both the target and a tool-only shell:

```nix
# flake.nix (x86_64 Linux target and deployment workstation)
{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
  };
  outputs = { nixpkgs, disko, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      nixosConfigurations.server = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [ disko.nixosModules.disko ./configuration.nix ];
      };
      devShells.${system}.default = pkgs.mkShellNoCC {
        packages = [ pkgs.nixos-anywhere pkgs.nixos-rebuild ];
      };
    };
}
```

Run `nix flake lock` to add disko without updating the existing nixpkgs entry, then `nix develop`. Keep the resulting lock. This is an online deployment extension, not part of the preloaded guest lab. On another architecture, select the appropriate target and deployment-shell systems separately.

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
let diskDevice = "/dev/sda"; in   # replace after checking: ssh target lsblk
{
  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")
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
nixos-anywhere --flake .#server --vm-test

# first install: partitions, formats, installs, reboots
nix build .#nixosConfigurations.server.config.system.build.toplevel
nixos-anywhere --flake .#server --target-host root@target-host
#   (password auth: export SSH_PASS=…, then add --env-password)

# later updates: no nixos-anywhere needed
nix flake update nixpkgs
nixos-rebuild switch --flake .#server --target-host root@target-host
```

## See also
- [terraform.md](terraform.md): provisioning the machine itself
- [binary-cache-server.md](binary-cache-server.md)
- [../07-nixos/configuration.md](../07-nixos/configuration.md)

---
Source: <https://nix.dev/tutorials/nixos/provisioning-remote-machines.html>

Flake workflow: <https://nix-community.github.io/nixos-anywhere/quickstart.html>
