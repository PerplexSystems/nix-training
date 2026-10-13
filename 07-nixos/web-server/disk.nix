{ ... }:
{
  # Match the downloadable training image's existing UEFI/ext4 layout.
  boot.loader.systemd-boot.enable = true;
  boot.growPartition = true;
  boot.initrd.availableKernelModules = [
    "virtio_pci"
    "virtio_blk"
  ];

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
}
