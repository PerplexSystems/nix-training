# Package and check a static site - 20 minutes

```sh
nix build -L
cat result/index.html
readlink result
```

Expected: an HTML page with `Hello, Gambiconf!` and three topics. A derivation can produce data or a website, not just an executable. `nix run` is not appropriate here: this output has no program to run.

Open `site.nix`: `runCommand` uses a standard environment **without a compiler**; `nativeBuildInputs` provides the build-time `jq` tool; `${./site.json}` and `${./render.jq}` declare local file inputs.

The flake uses `callPackage` to supply `runCommand` and `jq` by matching the
function arguments in `site.nix` with names in nixpkgs. You'll apply the same
refactor to GNU Hello in the [next step](../../06-nixpkgs/packaging.md#simplify-the-wrapper).

## Experiments

1. Edit the title in `site.json` and rebuild. Observe the changed store path.
2. Include `&` or `<` in the title. The renderer HTML-escapes the data.
3. Temporarily remove `jq` from `nativeBuildInputs`. The build fails with a missing command even if jq is installed on your host. Restore it.
4. Put malformed JSON in the fixture and read the failure with `nix build -L`. Restore valid JSON.

Restore the original title, then run the package-level content check:

```sh
nix flake check -L
```

Now change the title once more and observe the check fail even though the site
package itself still builds. Restore `Hello, Gambiconf!` and make the check
pass. A package build proves the artifact can be produced; a check asserts a
property expected of that artifact.

The fixture and renderer are version-controlled local files; building the page
itself makes no network requests. The first invocation can still fetch nixpkgs
and tools if they are not already present. Nix controls the declared build
environment, but deterministic inputs and instructions are still required for
bit-for-bit reproducible output.

Module 04 performs this same transformation in a writable development environment. Module 07 serves a self-contained copy with nginx.

---
Source: <https://nixos.org/manual/nixpkgs/unstable/#trivial-builder-runCommand>
