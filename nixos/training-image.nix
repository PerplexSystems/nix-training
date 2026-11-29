{
  config,
  lib,
  modulesPath,
  nixpkgs,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) efiArch;
  # The exact store path that a locked `tarball` input resolves to: the
  # imported tree named "source". With Nix >= 2.35 in the guest, a valid
  # path here lets flake evaluation reuse the preloaded pin with no
  # download. Referencing `pkgs.path` through package-typed options is not
  # enough: it gets re-imported under its basename, producing a
  # differently-named copy that no lock file resolves to.
  nixpkgsSource = builtins.path {
    path = nixpkgs.outPath;
    name = "source";
  };
  registration = pkgs.closureInfo {
    rootPaths = [
      config.system.build.toplevel
      nixpkgsSource
    ];
  };
in
{
  imports = [
    (modulesPath + "/image/repart.nix")
    ../07-nixos/web-server/disk.nix
    ./training-preload.nix
  ];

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
        storePaths = [
          config.system.build.toplevel
          nixpkgsSource
        ];
        # Store files alone are not valid Nix paths in a fresh guest database.
        # Keep this outside the system closure to avoid a self-reference.
        contents."/etc/nix-training-registration".source = "${registration}/registration";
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

  # The repart module describes its intermediate raw artifact by default.
  # Match the public image metadata to the converted artifact below.
  image.extension = lib.mkForce "qcow2";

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

}
