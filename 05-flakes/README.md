# 05 · Flakes

Flakes standardize **how Nix projects declare dependencies and expose results**. A `flake.nix` has `inputs` and `outputs`, and a `flake.lock` pins every input. The new `nix` CLI (`nix build`, `nix run`, `nix develop`) is built around them. Flakes are still *experimental*, but they are widely used.

**Prerequisites:** [04 · Shells](../04-shells/README.md) (for `nix develop`) and [01 · Language](../01-nix-language/README.md)

## Reading order
1. [flakes-concepts.md](flakes-concepts.md): what flakes solve, classic vs new CLI, pros, cons, and controversy
2. [flake-schema.md](flake-schema.md): `inputs`/`follows`, output conventions, and `flake.lock`
3. [flake-commands.md](flake-commands.md): flakeref syntax, `#attr` installables, and `nix flake …`

## Starter
```sh
mkdir hello-flake && cd hello-flake && git init
nix flake init            # default template
git add flake.nix
nix flake show
nix build && ./result/bin/hello
```

**Next:** [06 · Nixpkgs](../06-nixpkgs/README.md): what's inside `nixpkgs.legacyPackages`, and how to package software.

---
Sources:
- <https://nix.dev/concepts/flakes.html>
- <https://nix.dev/manual/nix/2.34/command-ref/new-cli/nix3-flake.html>
- <https://nixos-and-flakes.thiscute.world/nixos-with-flakes/introduction-to-flakes>
