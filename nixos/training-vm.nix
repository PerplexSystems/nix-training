{ ... }:
{
  # Share the guest settings with the independently usable NixOS lab.
  imports = [ ../07-nixos/web-server/guest.nix ];
}
