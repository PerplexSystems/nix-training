{ pkgs, ... }:
let
  site = import ./site.nix { inherit (pkgs) runCommand jq; };
in
{
  services.nginx = {
    enable = true;
    virtualHosts.training = {
      default = true;
      root = site;
    };
  };
  networking.firewall.allowedTCPPorts = [ 80 ];
}
