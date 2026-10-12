{ modulesPath, pkgs, ... }:
{
  imports = [ (modulesPath + "/profiles/minimal.nix") ];

  boot.kernelParams = [
    "console=tty0"
    (if pkgs.stdenv.hostPlatform.isAarch64 then "console=ttyAMA0,115200" else "console=ttyS0,115200n8")
  ];

  networking.hostName = "nix-training";
  hardware.enableRedistributableFirmware = false;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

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
    initialPassword = "gambi";
  };

  system.stateVersion = "25.11";
}
