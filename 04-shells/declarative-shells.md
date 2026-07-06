# Declarative Shells with `shell.nix`

> Put the environment in a version-controlled `shell.nix`: pinned nixpkgs, packages, env vars, and a startup hook. Anyone gets the same shell by running `nix-shell`.

## A basic `shell.nix`
```nix
let
  nixpkgs = fetchTarball "https://github.com/NixOS/nixpkgs/tarball/nixos-24.05";
  pkgs = import nixpkgs { config = {}; overlays = []; };  # ignore global user config
in
pkgs.mkShellNoCC {
  packages = with pkgs; [ cowsay lolcat ];

  GREETING = "Hello, Nix!";           # any extra attribute becomes an env var

  shellHook = ''
    echo $GREETING | cowsay | lolcat
  '';
}
```
```sh
nix-shell          # picks up ./shell.nix (or default.nix if there's no shell.nix)
```

## Key concepts
- **`mkShell` vs `mkShellNoCC`:** `mkShell` includes a C compiler toolchain (stdenv). `NoCC` skips it and is lighter for tool-only shells.
- Both are wrappers around `mkDerivation`, so they accept `buildInputs`, `nativeBuildInputs`, and so on. **`packages` is an alias for `nativeBuildInputs`.**
- **Env vars:** any unreserved attribute that can be coerced to a string is exported.
- **Protected vars:** `nix-shell` sets some variables itself, such as `PS1`. Set those in `shellHook` instead.
- **`shellHook`:** a bash snippet run after `$stdenv/setup` is sourced. It runs *only* in shells, never in real builds.
- Pin nixpkgs, either to a release branch tarball or better to a commit, and set `config = {}` and `overlays = []` so user-global settings can't leak in.

## Next steps
- Auto-activate the shell on `cd` with [direnv](https://nix.dev/guides/recipes/direnv) (`use nix` / `use flake`).
- Manage pins with `npins`, or switch to flakes and a lock file ([../05-flakes/](../05-flakes/README.md)).

## See also
- [ad-hoc-shells.md](ad-hoc-shells.md)
- [nix-shell-vs-nix-develop.md](nix-shell-vs-nix-develop.md)
- [../06-nixpkgs/stdenv.md](../06-nixpkgs/stdenv.md): what `mkDerivation` provides

---
Source: <https://nix.dev/tutorials/first-steps/declarative-shell.html>
