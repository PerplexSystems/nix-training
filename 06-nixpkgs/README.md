# 06 · Nixpkgs

**Nixpkgs** is the Nix package collection: 100k+ package recipes plus the conventions and helpers (`callPackage`, `stdenv`, `lib`, fetchers, overlays) for building your own. It isn't just a pile of binaries. It's a library of *functions* that you can customize down to the whole-ecosystem level.

**Prerequisites:** [03 · Derivations](../03-derivations/README.md) and [01 · Language](../01-nix-language/README.md)

## Three-hour workshop

Complete only the [`callPackage` refactor](packaging.md#simplify-the-wrapper)
after the module 03 packages. It connects package functions to the nixpkgs
package set without opening the larger customization topics below.

## Extended reading order

1. [callpackage.md](callpackage.md): recipes as functions, automatic
   arguments, and `callPackageWith`.
2. [packaging.md](packaging.md): build the optional standalone
   [icat flake](icat/README.md) and diagnose missing dependencies.
3. [stdenv.md](stdenv.md): phases, hooks, dependency categories, and
   `finalAttrs`.
4. [overrides and overlays](overrides-and-overlays.md): `override`,
   `overrideAttrs`, and package-set overlays.

## Anatomy of a recipe
```nix
{ lib, stdenv, fetchFromGitHub, cmake, zlib }:     # ← deps, filled by callPackage
stdenv.mkDerivation (finalAttrs: {
  pname = "thing"; version = "1.0";
  src = fetchFromGitHub { owner = "o"; repo = "thing"; rev = "v${finalAttrs.version}"; hash = "…"; };
  nativeBuildInputs = [ cmake ];                   # ← build-time tools
  buildInputs = [ zlib ];                          # ← runtime libs
  meta = { description = "…"; license = lib.licenses.mit; };
})
```

**Next:** [07 · NixOS](../07-nixos/README.md): use the same ideas to build an entire operating system.

---
Sources:
- <https://nix.dev/tutorials/callpackage.html>
- <https://nix.dev/tutorials/packaging-existing-software.html>
- <https://nixos.org/manual/nixpkgs/stable/>
