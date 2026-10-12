{
  config,
  lib,
  modulesPath,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) efiArch;
in
{
  imports = [ (modulesPath + "/image/repart.nix") ];

  # Build the image with systemd-repart entirely in userspace, so no
  # KVM-capable builder (e.g. GitHub's ARM runners) is required.
  image.repart = {
    enable = true;
    name = "nix-training-${pkgs.stdenv.hostPlatform.parsed.cpu.name}";
    # Compress the final qcow2 with qemu-img instead of the raw image.
    compression.enable = false;
    # The Nix store is inode-heavy; mkfs.ext4 defaults are too low for it.
    mkfsOptions.ext4 = [
      "-i"
      "8192"
    ];
    partitions = {
      esp = {
        contents = {
          # Fallback bootloader path, so the image also boots on UEFI
          # firmware without any NVRAM boot entries.
          "/EFI/BOOT/BOOT${lib.toUpper efiArch}.EFI".source =
            "${config.systemd.package}/lib/systemd/boot/efi/systemd-boot${efiArch}.efi";
          # Unified kernel image (kernel + initrd + cmdline), which
          # systemd-boot discovers automatically in /EFI/Linux.
          "/EFI/Linux/${config.system.boot.loader.ukiFile}".source =
            "${config.system.build.uki}/${config.system.boot.loader.ukiFile}";
        };
        repartConfig = {
          Type = "esp";
          Format = "vfat";
          Label = "ESP";
          # aarch64 kernels and initrds are roughly twice as large.
          SizeMinBytes = if pkgs.stdenv.hostPlatform.isx86_64 then "512M" else "1G";
        };
      };
      root = {
        storePaths = [ config.system.build.toplevel ];
        repartConfig = {
          Type = "root";
          Format = "ext4";
          Label = "nixos";
          Minimize = "guess";
          SizeMinBytes = "8G";
        };
      };
    };
  };

  # Convert the raw repart image to a compressed qcow2 within the same
  # derivation, so the large raw file never lands in the Nix store.
  system.build.image = lib.mkForce (
    config.image.repart.image.overrideAttrs (previousAttrs: {
      nativeBuildInputs = previousAttrs.nativeBuildInputs ++ [ pkgs.qemu-utils ];

      postBuild = ''
        qemu-img convert -f raw -O qcow2 -c ${config.image.baseName}.raw ${config.image.baseName}.qcow2
        rm ${config.image.baseName}.raw
      '';
    })
  );

  boot.loader.systemd-boot.enable = true;

  boot.growPartition = true;

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      autoResize = true;
      fsType = "ext4";
    };
    "/boot" = {
      device = "/dev/disk/by-label/ESP";
      fsType = "vfat";
    };
  };

  # Do not embed the full nixpkgs source just to provide a local flake registry.
  nixpkgs.flake.setNixPath = false;
  nixpkgs.flake.setFlakeRegistry = false;

  # Students use the prebuilt guest; installer and rebuild commands needlessly
  # pull Python and other large tools into its store closure.
  system.disableInstallerTools = true;

  boot.initrd.availableKernelModules = [
    "virtio_pci"
    "virtio_blk"
  ];
}
