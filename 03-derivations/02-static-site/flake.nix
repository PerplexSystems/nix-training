{
  description = "Build a static page from local JSON with jq";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

  outputs =
    { nixpkgs, ... }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      mkSite =
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        pkgs.callPackage ./site.nix { };
    in
    {
      packages = forAllSystems (
        system:
        let
          site = mkSite system;
        in
        {
          inherit site;
          default = site;
        }
      );

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          site = mkSite system;
        in
        {
          site-content =
            pkgs.runCommand "training-site-content-check"
              {
                nativeBuildInputs = [ pkgs.gnugrep ];
              }
              ''
                grep -F '<h1>Hello, Gambiconf!</h1>' ${site}/index.html
                touch "$out"
              '';
        }
      );
    };
}
