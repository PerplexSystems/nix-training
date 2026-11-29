# The Standard Environment (`stdenv.mkDerivation`)

> `stdenv.mkDerivation` wraps the raw `derivation`. It gives you a GNU toolchain, a generic builder with overridable **phases**, and structured **dependency lists**. For `./configure && make && make install` projects, you write no build script at all.

## Minimal usage
```nix
stdenv.mkDerivation (finalAttrs: {
  pname = "libfoo";
  version = "1.2.3";                               # name = "${pname}-${version}"
  src = fetchurl {
    url = "http://example.org/libfoo-${finalAttrs.version}.tar.bz2";
    hash = "sha256-…";
  };
  nativeBuildInputs = [ pkg-config cmake ];        # run during the build
  buildInputs = [ zlib openssl ];                  # linked into or used by the output
})
```
- **`finalAttrs` (fixed point)** is preferred over `rec`. `rec` is purely syntactic and ignores later `overrideAttrs`, while `finalAttrs` always sees the final, overridden values (and `finalAttrs.finalPackage`).

## What stdenv provides
GCC (C/C++), coreutils, findutils, diffutils, sed, grep, awk, tar, gzip/bzip2/xz, GNU make, **bash** (used for all builders), patch, and on Linux `patchelf`.

## Phases
The generic builder runs, in order:
`unpackPhase → patchPhase → configurePhase → buildPhase → checkPhase → installPhase → fixupPhase → installCheckPhase → distPhase`

Override any of them, and keep the hooks:
```nix
buildPhase = ''
  runHook preBuild
  gcc foo.c -o foo
  runHook postBuild
'';
installPhase = ''
  runHook preInstall
  mkdir -p $out/bin && cp foo $out/bin
  runHook postInstall
'';
```
You can also supply `builder = ./builder.sh;`. stdenv still sets up the environment, and you can call `genericBuild` from inside it.

### Replaying phases in `nix-shell`
```sh
cd "$(mktemp -d)"; nix-shell '<nixpkgs>' -A some_package
export out=$(pwd)/out
phases="${prePhases[*]:-} unpackPhase patchPhase" genericBuild
phases="buildPhase" genericBuild      # repeat as often as needed
echo "$buildPhase"  ||  type buildPhase   # inspect a phase
```
The shell env differs slightly from the sandbox (TMPDIR, writable outputs, impure vars). If behavior diverges, use `nix-build --keep-failed` or `breakpointHook`.

## Dependency attributes
| Attribute | Put here… | Example |
|---|---|---|
| `nativeBuildInputs` | tools **executed during the build**, and setup hooks | `cmake`, `pkg-config`, `makeWrapper` |
| `buildInputs` | things **linked into or used by the output at runtime** | `zlib`, `openssl`, `libseccomp` |
| `nativeCheckInputs` / `checkInputs` | test tools / test libraries (only when `doCheck = true`) | `pytestCheckHook` / `qcheck` |
| `propagatedBuildInputs` | runtime deps that *dependents* also need | Python libraries |
| `propagatedNativeBuildInputs` | build tools that dependents also need | |
| `depsBuildBuild`, `depsBuildTarget`, `depsHostHost`, `depsTargetTarget` | cross-compilation edge cases (compilers, etc.) | `buildPackages.stdenv.cc` |

- The two criteria are independent. `wayland` goes in **both** lists: it is a runtime lib, and `wayland-scanner` runs during the build.
- The `bin/` of anything that runs on the build platform is added to `PATH`.
- Store paths written into the output (e.g. via `substituteInPlace` or `wrapProgram --prefix PATH`) become runtime deps automatically, even if they aren't listed.
- **`strictDeps = true`** enforces correct placement, which matters for cross-compiling. It is the default in the Go, Rust, Python, OCaml, and similar builders.

## Other useful attributes
- `enableParallelBuilding = true` passes `-j$NIX_BUILD_CORES` (the default for cmake, meson, qmake).
- `NIX_DEBUG = 1…7` controls verbosity: at 1+ the compiler and linker wrappers print full command lines, at 6+ you get `set -x` in setup, and at 7 also in the wrappers.
- `__structuredAttrs = true`. The Nixpkgs manual says:

  > `__structuredAttrs` is a complete replacement for the way attributes are handled currently, and is the preferred default.
  >
  > All new top level packages must enable `__structuredAttrs`.
  >
  > — [Nixpkgs manual, `__structuredAttrs`](https://nixos.org/manual/nixpkgs/unstable/#var-stdenv-__structuredAttrs)

  With it enabled, attributes meant as environment variables go in `env = { … };`.
- `doCheck`, `separateDebugInfo`, `meta`, `passthru`.

## See also
- [packaging.md](packaging.md): a guided example
- [../03-derivations/derivations.md](../03-derivations/derivations.md): what `mkDerivation` generates
- [../04-shells/declarative-shells.md](../04-shells/declarative-shells.md): `mkShell` is built on it

---
Source: <https://nixos.org/manual/nixpkgs/stable/#chap-stdenv> (sections "Using stdenv", "Tools provided", "Specifying dependencies", "Attributes"; the phase order comes from the "Phases" section)
