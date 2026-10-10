{
  config,
  lib,
  modulesPath,
  pkgs,
  ...
}:
{
  imports = [ (modulesPath + "/virtualisation/disk-image.nix") ];

  image.baseName = "nix-training-${pkgs.stdenv.hostPlatform.parsed.cpu.name}";
  image.efiSupport = pkgs.stdenv.hostPlatform.isAarch64;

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

  # The standard disk image module copies the entire nixpkgs source as a channel.
  # Omit it so the downloadable image contains only the installed system.
  system.build.image = lib.mkForce (
    import (pkgs.path + "/nixos/lib/make-disk-image.nix") {
      inherit config lib pkgs;
      inherit (config.virtualisation) diskSize;
      inherit (config.image) baseName;
      format = "qcow2-compressed";
      partitionTableType = if config.image.efiSupport then "efi" else "legacy";
      copyChannel = false;
    }
  );
}
