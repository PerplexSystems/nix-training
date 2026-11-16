{
  description = "Build GNU Hello from the Hausdorff Labs presentation recipe";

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
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          hello = import ./hello.nix {
            inherit (pkgs) stdenv fetchurl;
          };
        in
        {
          inherit hello;
          default = hello;
        }
      );
    };
}
