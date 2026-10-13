{
  description = "A standalone NixOS web server for the training guest";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

  outputs =
    { nixpkgs, ... }:
    let
      mkLab =
        system:
        nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [ ./configuration.nix ];
        };
    in
    {
      nixosConfigurations = {
        web-lab-x86_64 = mkLab "x86_64-linux";
        web-lab-aarch64 = mkLab "aarch64-linux";
      };

      checks = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (system: {
        web = nixpkgs.legacyPackages.${system}.testers.runNixOSTest (import ./test.nix);
      });
    };
}
