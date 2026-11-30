{ modulesPath, pkgs, ... }:
{
  imports = [ (modulesPath + "/profiles/minimal.nix") ];

  boot.kernelParams = [
    "console=tty0"
    (if pkgs.stdenv.hostPlatform.isAarch64 then "console=ttyAMA0,115200" else "console=ttyS0,115200n8")
  ];

  networking.hostName = "nix-training";
  hardware.enableRedistributableFirmware = false;

  # Nix >= 2.35 marks locked inputs final and reuses their store paths when
  # already valid, so the preloaded pin evaluates without re-fetching the
  # channel tarball. Older Nix always downloads it, defeating the offline
  # preloaded image.
  nix.package = pkgs.nixVersions.nix_2_35 or pkgs.nixVersions.latest;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  # The lock supplies nixpkgs; the guest does not need a registry or NIX_PATH.
  nixpkgs.flake.setNixPath = false;
  nixpkgs.flake.setFlakeRegistry = false;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "no";
    };
  };

  users.users.gambi = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    # Disposable training guest; do not reuse this password on a real host.
    initialPassword = "gambi";
  };

  system.disableInstallerTools = true;
  system.tools.nixos-rebuild.enable = true;
  environment.systemPackages = [
    pkgs.curl
    pkgs.jq
    pkgs.nano
    pkgs.gnumake
  ];

  system.stateVersion = "25.11";
}
