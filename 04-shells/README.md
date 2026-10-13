# 04 · Development shells

Use the same locked flake interface to enter a development environment: **`nix develop`**. A shell provides tools and environment variables for working on files; it does not build your project's final artifact or sandbox your interactive session.

**Prerequisites:** [03 · Derivations](../03-derivations/README.md).

## Hands-on order

1. [Plain flake shell](plain-flake-shell/README.md), 10 minutes: a compiler-free jq workspace with local data.
2. From the GNU Hello exercise, `nix develop .#hello`: enter an existing package's build environment and reuse its dependencies.
3. [Devenv flake shell](devenv-shell/README.md), optional 5–10 minutes: the same task with named project commands.

The core shell adds only jq. Avoid language toolchains, dependency installation from npm/PyPI, API calls and background services during this introduction. The supplied locks share the training image's nixpkgs revision; devenv has additional framework dependencies and should be warmed separately.

## Reading order

1. [declarative-shells.md](declarative-shells.md): `devShells`, `mkShellNoCC`, variables and hooks.
2. [ad-hoc-shells.md](ad-hoc-shells.md): temporary tools with `nix shell` and explicit input selection.
3. [nix-shell-vs-nix-develop.md](nix-shell-vs-nix-develop.md): package environments, CLI distinctions and legacy reference.

## Quick reference

```sh
nix develop                         # default devShell of the current exercise
nix develop --command bash report.sh
nix develop .#hello                 # environment of a package output named hello
nix shell --inputs-from . nixpkgs#jq # temporary tools using this flake's input
```

**Next:** [05 · Flakes in depth](../05-flakes/README.md): compose and maintain the flakes you have been using.

---
Sources:
- <https://nix.dev/manual/nix/2.34/command-ref/new-cli/nix3-develop.html>
- <https://nixos.org/manual/nixpkgs/unstable/#sec-pkgs-mkShell>
