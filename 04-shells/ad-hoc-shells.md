# Ad hoc Shell Environments

> `nix-shell -p pkg…` gives you a temporary shell with any packaged program, and nothing is installed permanently. Pin nixpkgs with `-I` to make it reproducible.

## Key concepts
- Programs are available **only inside** the shell. After `exit` or Ctrl-D they're gone from your `PATH`, though they stay cached in the store until GC.
- Find package names at <https://search.nixos.org>. The package name can differ from the binary name, e.g. `nvim` comes from `neovim`.
- Shells nest. Running `nix-shell -p python3` inside another shell *adds* to the environment.

## Examples
```sh
nix-shell -p cowsay lolcat              # interactive shell
nix-shell -p cowsay --run "cowsay Nix"  # run one command and exit
nix-shell -p hello --run hello          # no quotes needed for a bare program name
nix-shell -p git neovim nodejs          # several tools at once
which git   # → /nix/store/…-git-2.38.3/bin/git
```

## Towards reproducibility
```sh
nix-shell -p git --run "git --version" --pure \
  -I nixpkgs=https://github.com/NixOS/nixpkgs/tarball/2a601aafdc5605a5133a2ca506a34a3a73377247
```
- `--run CMD` runs a non-interactive command, then exits.
- `--pure` clears most of the environment (it keeps `HOME`, `USER`, `DISPLAY`, …), so only Nix-provided tools are visible. It's great for one-liners but annoying for development, since your editor disappears.
- `-I nixpkgs=<tarball>` pins **exactly** which nixpkgs revision supplies the packages.

## New CLI equivalents (flakes)
```sh
nix shell nixpkgs#cowsay nixpkgs#lolcat   # like nix-shell -p (but no stdenv setup)
nix run nixpkgs#hello                     # like --run for a package's main program
```

## Gotchas
- Without pinning, the same command gives different versions on different machines, depending on the local channel.
- Free space afterwards with `nix-collect-garbage`.

## See also
- [declarative-shells.md](declarative-shells.md): put this in a file
- [nix-shell-vs-nix-develop.md](nix-shell-vs-nix-develop.md)
- [../01-nix-language/scope.md](../01-nix-language/scope.md): how `-I` and `NIX_PATH` work

---
Source: <https://nix.dev/tutorials/first-steps/ad-hoc-shell-environments.html>
