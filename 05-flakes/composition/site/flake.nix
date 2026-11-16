{
  description = "A bundled copy of the static-site exercise, usable independently";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

  outputs =
    { nixpkgs, ... }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
    in
    {
      packages = forAllSystems (system: {
        default = import ./site.nix {
          inherit (nixpkgs.legacyPackages.${system}) runCommand jq;
        };
      });
    };
}
