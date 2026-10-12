{
  description = "Nix training development shell and QEMU image";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

    devenv = {
      url = "github:cachix/devenv";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-parts.url = "github:hercules-ci/flake-parts";

    treefmt-nix.url = "github:numtide/treefmt-nix";

    nix2container = {
      url = "github:nlewo/nix2container";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mk-shell-bin.url = "github:rrbutani/nix-mk-shell-bin";
  };

  outputs =
    inputs@{
      self,
      flake-parts,
      nixpkgs,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.devenv.flakeModule
        inputs.treefmt-nix.flakeModule
      ];
      systems = nixpkgs.lib.systems.flakeExposed;

      flake.nixosConfigurations = {
        training-vm = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [ ./nixos/training-vm.nix ];
        };
        training-image = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./nixos/training-vm.nix
            ./nixos/training-image.nix
          ];
        };
        training-vm-aarch64 = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          modules = [ ./nixos/training-vm.nix ];
        };
        training-image-aarch64 = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          modules = [
            ./nixos/training-vm.nix
            ./nixos/training-image.nix
          ];
        };
      };

      perSystem =
        {
          pkgs,
          lib,
          system,
          ...
        }:
        {
          # This sets `pkgs` to a nixpkgs with allowUnfree option set.
          _module.args.pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };

          packages =
            lib.optionalAttrs (system == "x86_64-linux") {
              qemu-image = self.nixosConfigurations.training-image.config.system.build.image;
            }
            // lib.optionalAttrs (system == "aarch64-linux") {
              qemu-image = self.nixosConfigurations.training-image-aarch64.config.system.build.image;
            };

          # nix fmt + nix flake check (auto-wired by flakeModule)
          treefmt = {
            projectRootFile = "flake.nix";
            programs.actionlint.enable = true;
            programs.nixfmt.enable = true;
          };

          # Native Nix devShells replacement
          devShells = {
            # nix develop .#ci
            ci = pkgs.mkShell {
              name = "ci-shell";
              packages = [
                pkgs.gnumake
                pkgs.openssh
                pkgs.qemu
                pkgs.sshpass
              ];

              shellHook = ''
                echo "Entering CI shell..."
              '';
            };
          };

          devenv.shells.default = {
            devenv.root =
              let
                workingDirectory = builtins.getEnv "PWD";
              in
              if workingDirectory == "" then builtins.toString ./. else workingDirectory;

            # OCI packaging is defined above; disable devenv's implicit shell
            # containers so flake checks do not require unrelated container inputs.
            containers = lib.mkForce { };

            packages = with pkgs; [
              bash
              gnumake
              qemu
            ];

            enterShell = ''
              echo "Starting Development Environment..."
            '';
          };
        };
    };
}
