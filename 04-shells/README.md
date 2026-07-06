# 04 · Shells

Nix shells give you **per-project, reproducible development environments**. No global installs are needed, and every teammate gets the same tool versions. A shell is really a derivation's build environment with its dependencies realised.

**Prerequisites:** [03 · Derivations](../03-derivations/README.md) (a shell is a derivation you *enter* rather than build)

## Reading order
1. [ad-hoc-shells.md](ad-hoc-shells.md): `nix-shell -p`, `--run`, `--pure`, and pinning with `-I`
2. [declarative-shells.md](declarative-shells.md): `shell.nix` with `mkShellNoCC`, env vars, and `shellHook`
3. [nix-shell-vs-nix-develop.md](nix-shell-vs-nix-develop.md): classic vs flake CLI, phases, and shebang scripts

## Quick reference
```sh
nix-shell -p jq curl                 # throwaway tools
nix-shell                            # enter ./shell.nix
nix develop                          # enter the flake's devShells.<system>.default
nix shell nixpkgs#jq                 # just add to PATH (new CLI)
```

**Next:** [05 · Flakes](../05-flakes/README.md): replace `fetchTarball` pins with a lock file.

---
Sources:
- <https://nix.dev/tutorials/first-steps/ad-hoc-shell-environments.html>
- <https://nix.dev/tutorials/first-steps/declarative-shell.html>
- <https://nix.dev/manual/nix/2.34/command-ref/nix-shell.html>
- <https://nix.dev/manual/nix/2.34/command-ref/new-cli/nix3-develop.html>
