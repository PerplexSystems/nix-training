# Build GNU Hello - 30 minutes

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

Inspect the runtime closure and compare it with the build environment:

```sh
nix path-info --closure-size ./result
nix path-info --recursive ./result
```

The source fetcher's hash identifies expected source contents. Do not replace
it with an empty hash in the offline workshop: changing the fixed-output
identity can require a network fetch even when the correct source was preloaded.

## Diagnose a deterministic failure

Temporarily add this attribute inside `stdenv.mkDerivation` in `hello.nix`:

```nix
postCheck = ''
  echo "Deliberate workshop failure" >&2
  false
'';
```

Run `nix build -L`, find the failed check after the ordinary upstream tests,
and inspect `nix log .#hello`. Remove `postCheck` and rebuild before continuing.
This failure needs no network and demonstrates that checks are part of the
package build.

## Enter the build environment

```sh
nix develop .#hello
type -a cc make
exit
```

This enters the package's build environment without running its complete build. It is different from installing Hello as a shell tool. Module 04 returns to this distinction.

Checkpoint: identify the pinned source, automatic stdenv phases, upstream
check, installed output, runtime closure, and compiler-bearing build
environment.

**Next:** [build a static site](../02-static-site/README.md).

---
Sources:
- <https://github.com/hausdorff-labs/nixos-presentation/blob/main/examples/hello/hello.nix>
- <https://nix.dev/tutorials/packaging-existing-software.html>
