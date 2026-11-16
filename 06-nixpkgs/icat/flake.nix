{
  description = "Optional packaging exercise: icat from the nix.dev tutorial";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

  outputs =
    { nixpkgs, ... }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      packages = forAllSystems (
        system:
        let
          icat = nixpkgs.legacyPackages.${system}.callPackage ./icat.nix { };
        in
        {
          inherit icat;
          default = icat;
        }
      );
    };
}
