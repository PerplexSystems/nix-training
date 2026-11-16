# Build GNU Hello · 10–15 minutes

This recipe is adapted from [Hausdorff Labs' GNU Hello example](https://github.com/hausdorff-labs/nixos-presentation/tree/main/examples/hello): the same version, source archive, hash and enabled checks, with a standalone flake supplying dependencies.

```sh
nix flake show
nix build -L
./result/bin/hello
nix run -- --greeting="Hello, Gambiconf!"
nix log .#hello
```

Expected: `Hello, world!`, then your greeting. The build logs show unpacking, configuring, compiling, checking and installing. Checks are enabled **inside `mkDerivation`**, not as a top-level flake output.

## Follow the dependency chain

`flake.nix` takes the locked nixpkgs package set and explicitly passes `stdenv` and `fetchurl` to `hello.nix`. That function returns a derivation. `stdenv` recognizes Hello's Autotools project, so no custom build phases are needed.

Look for `configure`, `make`, the test results and installation under `$out`. Running `nix build` again reuses the available output. Changing the runtime greeting does not change the derivation.

## Hash experiment

In `hello.nix`, temporarily replace `sha256` with `""`, then run `nix build -L`. The fetcher reports a mismatch and the hash it actually computed. Restore the supplied hash and build again. A cached archive with the correct hash is not evidence that arbitrary network access is available to normal builders.

## Enter the build environment

```sh
nix develop .#hello
type -a cc make
exit
```

This enters the package's build environment without running its complete build. It is different from installing Hello as a shell tool. Module 04 returns to this distinction.

**Next:** [build a static site](../02-static-site/README.md).

---
Sources:
- <https://github.com/hausdorff-labs/nixos-presentation/blob/main/examples/hello/hello.nix>
- <https://nix.dev/tutorials/packaging-existing-software.html>
