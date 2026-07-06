# Packaging Existing Software (walkthrough)

> Package `hello` (autotools, no extra dependencies) and then `icat` (GitHub source, missing libraries, no `make install`). Along the way you'll see the typical errors and how to fix them.

## 1. Skeleton + source
```nix
# hello.nix
{ stdenv, fetchzip }:
stdenv.mkDerivation {
  pname = "hello";
  version = "2.12.1";                    # without pname+version (or name): "derivation name missing"
  src = fetchzip {
    url = "https://ftp.gnu.org/gnu/hello/hello-2.12.1.tar.gz";
    sha256 = "";                         # leave it empty → the error tells you the right hash
  };
}
```
```nix
# default.nix: supplies the arguments
let
  nixpkgs = fetchTarball "https://github.com/NixOS/nixpkgs/tarball/nixos-24.05";
  pkgs = import nixpkgs { config = {}; overlays = []; };
in {
  hello = pkgs.callPackage ./hello.nix { };
  icat  = pkgs.callPackage ./icat.nix { };
}
```

| Error | Meaning | Fix |
|---|---|---|
| `cannot evaluate a function that has an argument without a value ('stdenv')` | you ran `nix-build hello.nix` on a bare function | use `callPackage` in `default.nix`, then `nix-build -A hello` |
| `hash mismatch in fixed-output derivation … got: sha256-…` | expected, since the hash was empty | paste the `got:` hash |

`stdenv` recognizes autotools, so `hello` needs **no build instructions**: configure, make, and make install run automatically.

## 2. A package with dependencies (`icat`)
```nix
{ stdenv, fetchFromGitHub, imlib2, xorg }:
stdenv.mkDerivation {
  pname = "icat";
  version = "v0.5";
  src = fetchFromGitHub {
    owner = "atextor"; repo = "icat"; rev = "v0.5";
    sha256 = "0wyy2ksxp95vnh71ybj1bbmqd5ggp13x3mk37pzr99ljs9awy8ka";
  };
  buildInputs = [ imlib2 xorg.libX11 ];
  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp icat $out/bin
    runHook postInstall
  '';
}
```
Get a hash up front with `nix-prefetch-url --unpack <tarball-url> --type sha256`. You need `--unpack` because fetchers hash the *unpacked* tree.

| Error | Fix |
|---|---|
| `fatal error: Imlib2.h: No such file` | add `imlib2` to the args and to `buildInputs` |
| `fatal error: X11/Xlib.h: No such file` | add `xorg` and use `xorg.libX11` (laziness means the rest of `xorg` is never evaluated) |
| `make: *** No rule to make target 'install'` | write your own `installPhase` that copies into `$out` |

## Finding the right package
- <https://search.nixos.org/packages>, filtered by package set (e.g. `xorg`)
- Search the nixpkgs source: `rg -i "libx11 =" pkgs` in a shallow clone
- `nix-locate` (from `nix-index`) to find which package provides a file

## Habits
- Always wrap custom phases in `runHook pre<Phase>` / `runHook post<Phase>` so others can hook in.
- `nix-build` with no `-A` builds every attribute, giving `result`, `result-2`, …
- Read failures with `nix log /nix/store/…drv`.

## See also
- [stdenv.md](stdenv.md): phases and dependency types in depth
- [callpackage.md](callpackage.md)
- [../03-derivations/debugging.md](../03-derivations/debugging.md)

---
Source: <https://nix.dev/tutorials/packaging-existing-software.html>
