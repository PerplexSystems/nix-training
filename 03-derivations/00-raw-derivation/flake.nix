{
  description = "A primitive derivation that writes a greeting";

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
        default = import ./greeting.nix {
          inherit system;
          inherit (nixpkgs.legacyPackages.${system}) bash;
        };
      });
    };
}
