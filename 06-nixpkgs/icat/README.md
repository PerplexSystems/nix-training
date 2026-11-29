# Package icat · optional, 15–20 minutes

This Linux exercise adapts the second package in the [official nix.dev packaging tutorial](https://nix.dev/tutorials/packaging-existing-software.html#a-package-with-dependencies). On macOS, use the training guest.

```sh
nix build -L
nix run -- sample.ppm
```

The build produces `result/bin/icat`. Run it in a UTF-8, color-capable terminal to display the tiny local image. Rendering depends on the terminal; the important packaging result is the installed executable.

## From explicit application to `callPackage`

In module 03 the flake explicitly supplied `stdenv` and `fetchurl`. Here `pkgs.callPackage ./icat.nix { }` fills function arguments by matching their names in `pkgs`.

## Reproduce the packaging failures

Start from the working recipe, making one temporary edit at a time:

1. Remove `imlib2` from `buildInputs`; build and find the missing header.
2. Restore it; remove `libx11` to explore the X11 header dependency.
3. Restore both; remove `installPhase`. Compilation succeeds but `make install` has no target.
4. Restore the install phase and its pre/post hooks. Build again.

The tutorial uses the older `xorg.libX11` name; this pin provides `libx11`. Fetching from GitHub hashes the unpacked source tree, unlike `fetchurl`'s archive-byte hash in Hello.

This example downloads image and X11 libraries, so it is an extension rather than part of the small-download core. Its closure is preloaded in the training image so the optional exercise also works offline.
