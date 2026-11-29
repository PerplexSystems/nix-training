# Packaging existing software

You already compiled [GNU Hello](../03-derivations/01-gnu-hello/README.md) with a standalone flake. Its `hello.nix` is a function of `stdenv` and `fetchurl`; the flake supplies those arguments explicitly.

## Simplify the wrapper

Work in the GNU Hello exercise directory:

```sh
cd ~/nix-training/03-derivations/01-gnu-hello
```

Before editing, record the package's derivation path:

```sh
before=$(nix path-info --derivation .#hello)
printf '%s\n' "$before"
```

In `flake.nix`, inside the per-system `let` block, replace:

```nix
hello = import ./hello.nix {
  inherit (pkgs) stdenv fetchurl;
};
```

with:

```nix
hello = pkgs.callPackage ./hello.nix { };
```

Run `nix build` and `nix run`, then compare the build plan:

```sh
after=$(nix path-info --derivation .#hello)
test "$before" = "$after"
```

The derivation is the same: dependency injection changed, not the package's
build inputs. `callPackage` inspects the package function's argument names and
supplies matching attributes from nixpkgs. Continue with
[callpackage.md](callpackage.md) for overrides after the core workshop.

## A package with dependencies

The standalone [icat exercise](icat/README.md) is adapted from nix.dev. Its working recipe includes:

- `fetchFromGitHub` with a fixed revision and unpacked-tree hash.
- `imlib2` and `libx11` in `buildInputs` for target headers/libraries.
- An explicit `installPhase` because the upstream Makefile has no install target.
- `runHook preInstall` and `runHook postInstall` around that custom phase.

```sh
cd icat
nix build -L
nix run -- sample.ppm
```

Remove dependencies or the install phase one at a time, inspect the errors, then restore the recipe. This optional exercise has a larger closure than the core examples.

## Finding dependencies

- Search <https://search.nixos.org/packages> for the package providing a missing library.
- Inspect the **pinned** nixpkgs source, since names change: this pin uses `libx11`, while the tutorial uses `xorg.libX11`.
- Use nix-index's `nix-locate` when you need to map a header or library filename to a package.
- Read `nix build -L` output or `nix log .#icat`; fix the first meaningful failure.

---
Source: <https://nix.dev/tutorials/packaging-existing-software.html>
