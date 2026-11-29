{
  description = "Compose a site flake, share nixpkgs, and check the result";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    site = {
      url = "path:./site";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, site, ... }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
    in
    {
      packages = forAllSystems (system: {
        default = site.packages.${system}.default;
      });

      apps = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          showSite = pkgs.writeShellApplication {
            name = "show-site";
            runtimeInputs = [ pkgs.coreutils ];
            text = "cat ${site.packages.${system}.default}/index.html";
          };
        in
        {
          default = {
            type = "app";
            program = "${showSite}/bin/show-site";
            meta.description = "Print the HTML supplied by the site input";
          };
        }
      );

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          page =
            pkgs.runCommand "check-training-page"
              {
                nativeBuildInputs = [ pkgs.gnugrep ];
              }
              ''
                grep -F '<h1>Hello, Gambiconf!</h1>' ${site.packages.${system}.default}/index.html
                touch "$out"
              '';
        }
      );
    };
}
