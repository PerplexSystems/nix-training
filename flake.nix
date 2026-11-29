{
  description = "Nix training development shell and QEMU image";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

    devenv = {
      url = "github:cachix/devenv";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-parts.url = "github:hercules-ci/flake-parts";

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      flake.nixosConfigurations =
        let
          mkTrainingSystem =
            system: extraModules:
            nixpkgs.lib.nixosSystem {
              inherit system;
              specialArgs = { inherit nixpkgs; };
              modules = [ ./nixos/training-vm.nix ] ++ extraModules;
            };
          vmModule = nixpkgs + "/nixos/modules/virtualisation/qemu-vm.nix";
        in
        {
          training-vm = mkTrainingSystem "x86_64-linux" [ vmModule ];
          training-image = mkTrainingSystem "x86_64-linux" [ ./nixos/training-image.nix ];
          training-vm-aarch64 = mkTrainingSystem "aarch64-linux" [ vmModule ];
          training-image-aarch64 = mkTrainingSystem "aarch64-linux" [ ./nixos/training-image.nix ];
        };

      perSystem =
        {
          pkgs,
          lib,
          system,
          ...
        }:
        let
          slides = pkgs.callPackage ./slides { };
          slidesSource = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              ./01-nix-language
              ./02-nix-store
              ./03-derivations
              ./04-shells
              ./05-flakes
              ./06-nixpkgs
              ./07-nixos
              ./slides
              ./WORKSHOP.md
              ./FACILITATOR.md
            ];
          };
        in
        {
          packages =
            lib.optionalAttrs (system == "x86_64-linux") {
              qemu-image = self.nixosConfigurations.training-image.config.system.build.image;
            }
            // lib.optionalAttrs (system == "aarch64-linux") {
              qemu-image = self.nixosConfigurations.training-image-aarch64.config.system.build.image;
            }
            // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
              inherit slides;
            };

          checks = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
            slides =
              pkgs.runCommand "nix-training-slides-check"
                {
                  nativeBuildInputs = [
                    pkgs.gnugrep
                    pkgs.poppler-utils
                    pkgs.python3
                    pkgs.qpdf
                  ];
                }
                ''
                  python3 ${./scripts/check-slides.py} ${slidesSource}
                  bash ${./scripts/check-slides-pdf.sh} ${slides}
                  touch "$out"
                '';
          };

          # nix fmt + nix flake check (auto-wired by flakeModule)
          treefmt = {
            projectRootFile = "flake.nix";
            programs.actionlint.enable = true;
            programs.nixfmt.enable = true;
          };

          # Tool-only environment used by the image workflow.
          devShells = {
            # nix develop .#ci
            ci = pkgs.mkShellNoCC {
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
          }
          // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
            slides = pkgs.mkShellNoCC {
              name = "slides-shell";
              packages = [
                pkgs.chromium
                pkgs.inter
                pkgs.jetbrains-mono
                pkgs.marp-cli
                pkgs.poppler-utils
                pkgs.qpdf
              ];

              FONTCONFIG_FILE = pkgs.makeFontsConf {
                fontDirectories = [
                  pkgs.inter
                  pkgs.jetbrains-mono
                ];
              };
            };
          };

          devenv.shells.default = {
            devenv.root =
              let
                workingDirectory = builtins.getEnv "PWD";
              in
              if workingDirectory == "" then builtins.toString ./. else workingDirectory;

            # Disable implicit containers: repository tooling only needs a shell.
            containers = lib.mkForce { };
            stdenv = pkgs.stdenvNoCC;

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
