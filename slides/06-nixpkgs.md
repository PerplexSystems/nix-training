---
marp: true
theme: nix-training
paginate: true
size: 16:9
title: "06 - Nixpkgs"
description: "Package recipes, callPackage, dependency categories, overrides, and overlays"
---

<!-- _class: title -->
<!-- Source: ../06-nixpkgs/README.md#06-nixpkgs -->

# 06 - Nixpkgs

## A package collection and a library for building packages

<!-- Presenter: Emphasize that nixpkgs contains functions and conventions, not only binaries. -->

---

<!-- _class: section -->
<!-- Source: ../06-nixpkgs/README.md#anatomy-of-a-recipe -->

# Nixpkgs connects recipes to dependencies

```nix
{ stdenv, fetchurl }:

stdenv.mkDerivation {
  pname = "hello";
  version = "2.12";
  src = fetchurl { /* fixed source */ };
  doCheck = true;
}
```

- A recipe is a function of its dependencies
- nixpkgs provides package values, builders, fetchers, and `lib`
- `stdenv.mkDerivation` adds the standard build phases and toolchain

<!-- Presenter: The argument names form the recipe's dependency interface. -->

---

<!-- Source: ../06-nixpkgs/callpackage.md#automatic-arguments -->

# `callPackage` performs dependency injection

For each function argument, it looks for the same name in `pkgs`.

```nix
hello = pkgs.callPackage ./hello.nix { };
```

Explicit values in the second argument win:

```nix
hello = pkgs.callPackage ./hello.nix {
  audience = "people";
};
```

The result is overridable because nixpkgs retains the function application.

<!-- Presenter: Name matching is convenient, but dependencies remain visible in the recipe signature. -->

---

<!-- _class: exercise -->
<!-- Source: ../06-nixpkgs/packaging.md#simplify-the-wrapper -->

# Refactor explicit import to `callPackage`

```nix
# Before
hello = import ./hello.nix {
  inherit (pkgs) stdenv fetchurl;
};

# After
hello = pkgs.callPackage ./hello.nix { };
```

The recipe does not change. Only its caller changes.

<!-- Presenter: Have learners identify where stdenv and fetchurl now come from. -->

---

<!-- _class: demo -->
<!-- Source: ../06-nixpkgs/packaging.md#simplify-the-wrapper -->

# Prove it is the same derivation

```sh
before=$(nix path-info --derivation .#hello)
# Refactor the wrapper, then:
nix build
nix run
after=$(nix path-info --derivation .#hello)
test "$before" = "$after"
```

If the paths match:

- dependency injection changed
- build inputs did not change
- the derivation identity stayed the same

<!-- Presenter: Compare derivation paths, not only output behavior. -->

---

<!-- Source: ../06-nixpkgs/stdenv.md#dependency-attributes -->

# Classify dependencies by role

| Attribute | Role | Examples |
|---|---|---|
| `nativeBuildInputs` | executed while building | `cmake`, `pkg-config` |
| `buildInputs` | linked into or used by output | `zlib`, `openssl` |
| `nativeCheckInputs` | test tools | test runner hooks |
| `checkInputs` | test libraries | test-only libraries |
| `propagatedBuildInputs` | needed by dependents | Python libraries |

`strictDeps = true` helps expose incorrect placement, especially when cross-compiling.

<!-- Presenter: Build platform versus host platform is independent from build time versus runtime. -->

---

<!-- _class: section -->
<!-- Source: ../06-nixpkgs/overrides-and-overlays.md#overrides-which-one -->

# Customize at the narrowest scope

```nix
pkg.override { withRuby = false; }

pkg.overrideAttrs (final: prev: {
  patches = (prev.patches or [ ]) ++ [ ./fix.patch ];
})

final: prev: {
  hello = prev.hello.overrideAttrs { separateDebugInfo = true; };
}
```

- `override`: change recipe function arguments
- `overrideAttrs`: change `mkDerivation` attributes
- overlay: change or extend the package set for all consumers

In an overlay, use `prev` for the package being replaced and `final` for dependencies.

<!-- Presenter: Prefer a local override unless package-set-wide propagation is required. -->

---

<!-- _class: recap -->
<!-- Source: ../06-nixpkgs/README.md#extended-reading-order -->

# Package workflow

1. Express the recipe as a function of dependencies.
2. Let `callPackage` wire matching names from `pkgs`.
3. Verify refactors by comparing derivation paths.
4. Put tools and target libraries in the correct dependency lists.
5. Use `override`, `overrideAttrs`, or an overlay according to scope.

Fix the first meaningful build failure; do not add dependencies blindly.

<!-- Presenter: Transition from one package closure to a complete NixOS system closure. -->

---

<!-- _class: appendix -->
<!-- Source: ../06-nixpkgs/icat/README.md#reproduce-the-packaging-failures -->

# Appendix: diagnose `icat`

```sh
cd 06-nixpkgs/icat
nix build -L
nix run -- sample.ppm
```

One temporary edit at a time:

1. Remove `imlib2`: find the missing header.
2. Restore it; remove `libx11`: inspect the X11 failure.
3. Restore both; remove `installPhase`: compilation succeeds, install fails.
4. Restore the phase and its pre/post hooks.

This pin names the X11 dependency `libx11`, not `xorg.libX11`.

<!-- Presenter: Terminal rendering is secondary; the installed executable is the packaging result. -->
