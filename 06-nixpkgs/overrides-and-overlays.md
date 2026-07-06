# Overrides & Overlays

> **Overrides** change a single package. **Overlays** change or extend the *whole* package set, so every dependent sees the change.

## Overrides: which one?
| Function | Changes | Use when |
|---|---|---|
| `pkg.override { … }` | the **function arguments** (from `callPackage`) | toggling features or swapping deps: `{ withRuby = false; }` |
| `pkg.overrideAttrs (final: prev: { … })` | the **attrs passed to `mkDerivation`** | new version or src, patches, flags, phases. ✅ **Default choice.** |
| `pkg.overrideDerivation (old: { … })` | the **final raw derivation** | almost never. It's slow, forbidden in nixpkgs, and misses stdenv processing. |
| `lib.makeOverridable f args` | adds `.override` to any function result | writing your own overridable helpers |

```nix
pkgs.foo.override { barSupport = true; }
pkgs.foo.override (prev: { arg1 = prev.arg1; })        # access previous args

pkgs.hello.overrideAttrs (finalAttrs: prevAttrs: {
  pname = prevAttrs.pname + "-bar";
  patches = (prevAttrs.patches or [ ]) ++ [ ./fix.patch ];
})
pkgs.hello.overrideAttrs { separateDebugInfo = true; }  # no function needed

c = lib.makeOverridable ({ a, b }: { result = a + b; }) { a = 1; b = 2; };
(c.override { a = 4; }).result   # 6
```
Gotchas:
- `overrideDerivation` sees attributes that are **already evaluated**. Changing `name` won't update a `url` that interpolated `${name}`.
- Non-default option combinations may simply not build. Maintainers don't test every combination.

## Overlays
An overlay is a function `final: prev: { … }`:
```nix
final: prev: {
  boost = prev.boost.override { python = final.python3; };
  rr    = prev.callPackage ./pkgs/rr { stdenv = final.stdenv_32bit; };
  mpi   = final.mpich;                                    # switch an "alternative"
  blas  = prev.blas.override { blasProvider = final.mkl; };
}
```
- **`final`** (formerly `self`) is the finished package set *after all overlays*. Use it for **dependencies**.
- **`prev`** (formerly `super`) is the set *before this overlay*. Use it for the **thing you're overriding** and for helpers like `callPackage`.
- Overlays apply **in order**, and later ones win.

### Installing overlays
```nix
import <nixpkgs> { overlays = [ overlay1 overlay2 ]; }     # explicit (best)
nixpkgs.overlays = [ (final: prev: { … }) ];               # NixOS option
```
If no `overlays` argument is given, they're looked up from `<nixpkgs-overlays>` in `NIX_PATH`, or from `~/.config/nixpkgs/overlays.nix` or `~/.config/nixpkgs/overlays/` (not both). A directory is loaded in lexicographic order.
- NixOS `nixpkgs.overlays` does **not** affect `nix-env` and friends. To share one file, point both at the same `overlays.nix`.
- Avoid `pkgs.extend` and `appendOverlays`, since they recompute the whole fixpoint.
- `packageOverrides` in `config.nix` is an older, weaker form, like an overlay with only `prev`.

## See also
- [callpackage.md](callpackage.md): where `.override` comes from
- [stdenv.md](stdenv.md): `finalAttrs` and why `rec` breaks overrides
- [../05-flakes/flake-schema.md](../05-flakes/flake-schema.md): the `overlays.<name>` flake output

---
Sources:
- <https://nixos.org/manual/nixpkgs/stable/#chap-overrides>
- <https://nixos.org/manual/nixpkgs/stable/#chap-overlays>
