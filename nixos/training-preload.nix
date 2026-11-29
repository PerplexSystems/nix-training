{
  lib,
  pkgs,
  nixpkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  hello = import ../03-derivations/01-gnu-hello/hello.nix {
    inherit (pkgs) stdenv fetchurl;
  };
  # Building mkShell records its toolchain references in its output. Keeping
  # only Hello's executable would lose the compiler needed for nix develop.
  helloEnvironment = pkgs.mkShell { inputsFrom = [ hello ]; };
  jsonEnvironment = import ../04-shells/plain-flake-shell/devshell.nix { inherit pkgs; };
  greeting = import ../03-derivations/00-raw-derivation/greeting.nix {
    inherit system;
    inherit (pkgs) bash;
  };
  site = import ../03-derivations/02-static-site/site.nix { inherit (pkgs) runCommand jq; };
  siteContentCheck =
    pkgs.runCommand "training-site-content-check"
      {
        nativeBuildInputs = [ pkgs.gnugrep ];
      }
      ''
        grep -F '<h1>Hello, Gambiconf!</h1>' ${site}/index.html
        touch "$out"
      '';
  compositionApp = pkgs.writeShellApplication {
    name = "show-site";
    runtimeInputs = [ pkgs.coreutils ];
    text = "cat ${site}/index.html";
  };
  compositionCheck =
    pkgs.runCommand "check-training-page"
      {
        nativeBuildInputs = [ pkgs.gnugrep ];
      }
      ''
        grep -F '<h1>Hello, Gambiconf!</h1>' ${site}/index.html
        touch "$out"
      '';
  icat = pkgs.callPackage ../06-nixpkgs/icat/icat.nix { };
  # Retain icat's source and compiler environment so the optional dependency
  # debugging exercise can create new derivations without network access.
  icatEnvironment = pkgs.mkShell { inputsFrom = [ icat ]; };
  webSystem = nixpkgs.lib.nixosSystem {
    inherit system;
    modules = [ ../07-nixos/web-server/configuration.nix ];
  };
  # Prebuild both exact workshop states. This avoids retaining the entire
  # NixOS build closure (compilers, bootstrap tools, and upstream sources).
  webSystemV2 = webSystem.extendModules {
    modules = [
      {
        services.nginx.virtualHosts.training.root = lib.mkForce (
          import ../07-nixos/web-server/site.nix {
            inherit (pkgs) runCommand jq;
            data = (builtins.fromJSON (builtins.readFile ../07-nixos/web-server/site.json)) // {
              title = "Version two";
            };
          }
        );
      }
    ];
  };
  trainingSource = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../00-getting-started
      ../01-nix-language
      ../02-nix-store
      ../03-derivations
      ../04-shells
      ../05-flakes
      ../06-nixpkgs
      ../07-nixos
      ../08-declarative-infra
      ../nixos
      ../scripts
      ../slides
      ../.github
      ../.envrc
      ../.gitignore
      ../flake.nix
      ../flake.lock
      ../Makefile
      ../LICENSE
      ../README.md
      ../README.pt-br.md
      ../WORKSHOP.md
      ../FACILITATOR.md
      ../GLOSSARY.md
    ];
  };
in
{
  systemd.services.training-store-registration = {
    description = "Register the preloaded store in the guest Nix database";
    wantedBy = [ "multi-user.target" ];
    before = [
      "nix-daemon.service"
      "training-workspace.service"
    ];
    unitConfig.ConditionPathExists = "/etc/nix-training-registration";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      ${pkgs.nix}/bin/nix-store --store local --load-db < /etc/nix-training-registration
    '';
  };
  systemd.services.nix-daemon.requires = [ "training-store-registration.service" ];

  system.extraDependencies = [
    trainingSource
    pkgs.hello
    pkgs.bash
    # nix develop selects bashInteractive's outputsToInstall, including man.
    # Without this small output it tries rebuilding Bash on an offline guest.
    pkgs.bashInteractive.man
    hello
    hello.src
    helloEnvironment
    jsonEnvironment
    greeting
    site
    siteContentCheck
    compositionApp
    compositionCheck
    icat
    icat.src
    icatEnvironment
    webSystem.config.system.build.toplevel
    webSystemV2.config.system.build.toplevel
  ];

  # Copy once into a writable workspace. Rebuilds must not overwrite edits.
  systemd.services.training-workspace = {
    description = "Prepare the writable Nix training workspace";
    wantedBy = [ "multi-user.target" ];
    before = [ "sshd.service" ];
    requires = [ "training-store-registration.service" ];
    unitConfig.ConditionPathExists = "!/home/gambi/nix-training";
    serviceConfig.Type = "oneshot";
    script = ''
      install -d -o gambi -g users /home/gambi
      cp -R ${trainingSource} /home/gambi/nix-training
      chmod -R u+w /home/gambi/nix-training
      chown -R gambi:users /home/gambi/nix-training
    '';
  };
}
