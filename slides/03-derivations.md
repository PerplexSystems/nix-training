---
marp: true
theme: nix-training
paginate: true
size: 16:9
title: "03 - Derivations"
description: "From Nix evaluation to realised artifacts, with GNU Hello and a checked static site"
---

<!-- _class: title -->
<!-- Source: ../03-derivations/README.md#03--derivations -->

# 03 - Derivations

## From expression to artifact

Evaluation, build plans, isolated builds, and checks

<!-- Presenter note: Frame a derivation as the bridge between the language and the store. -->

---

<!-- _class: section -->
<!-- Source: ../03-derivations/README.md#core-workshop-path -->

# One question throughout

> Which inputs determine this artifact, and where can we observe that relationship?

By the end, you can:

- distinguish evaluation, instantiation, and realisation
- read a raw derivation and an `stdenv` package
- separate build dependencies from runtime references
- diagnose a build or check failure from its log

<!-- Presenter note: Keep returning to declared inputs and observable outputs. -->

---

<!-- Source: ../03-derivations/derivations.md#evaluation--instantiation--realisation -->

# Three distinct steps

```text
.nix expression
      | evaluate
      v
derivation value --instantiate--> .drv build plan
                                      | realise
                                      v
                              output in /nix/store
```

- Evaluation computes values.
- Instantiation records the build plan.
- Realisation builds locally or obtains the output from a substituter.

<!-- Presenter note: The .drv is neither source code nor the final artifact. -->

---

<!-- Source: ../03-derivations/00-raw-derivation/greeting.nix#L1-L12 -->

# The primitive

```nix
{ bash, system }:

builtins.derivation {
  name = "greeting";
  inherit system;
  builder = "${bash}/bin/bash";
  GREETING = "Hello from a derivation!";
  args = [
    "-c"
    ''printf '%s\n' "$GREETING" > "$out"''
  ];
}
```

Nix supplies `$out`; extra attributes become builder environment variables.

<!-- Presenter note: Point out that Bash is declared from the store, not taken from /bin. -->

---

<!-- _class: demo -->
<!-- Source: ../03-derivations/00-raw-derivation/README.md#a-raw-derivation---10-minutes -->

# Demo: inspect before building

From `03-derivations/00-raw-derivation/`:

```sh
nix derivation show
nix build -L
cat result
readlink result
```

Observe:

- JSON describes builder, arguments, environment, inputs, and output.
- `result` points to a store object containing one file.
- Rebuilding unchanged inputs reuses the result.

<!-- Presenter note: Ask learners to locate GREETING and the predicted output in the JSON. -->

---

<!-- _class: exercise -->
<!-- Source: ../03-derivations/00-raw-derivation/README.md#a-raw-derivation---10-minutes -->

# Exercise: change, fail, restore

1. Change `GREETING` and inspect the derivation again.
2. Build and compare the new derivation and output paths.
3. Replace the build command with `exit 1`.
4. Run `nix build -L` and read the first meaningful error.
5. Restore the original command before continuing.

```text
changed input -> changed build plan -> changed output identity
```

<!-- Presenter note: Allow the failure to be useful; do not debug by changing several inputs. -->

---

<!-- _class: section -->
<!-- Source: ../03-derivations/derivations.md#the-derivation-primitive -->

# Prefer higher-level builders

```text
builtins.derivation
        ^
        |
stdenv.mkDerivation        runCommand
        ^                       ^
        |                       |
compiled packages          small generated artifacts
```

All produce derivations. The wrappers provide conventions so recipes stay small.

<!-- Presenter note: Raw derivations explain the model; wrappers are the normal interface. -->

---

<!-- Source: ../03-derivations/01-gnu-hello/README.md#follow-the-dependency-chain -->

# `stdenv` supplies a phase pipeline

Typical phases for GNU Hello:

```text
unpack -> patch -> configure -> build -> check -> install -> fixup
```

- Hooks and package attributes can adjust the phases.
- `doCheck = true` enables upstream tests.
- `$out` is the installation destination.
- Logs reveal which phase was running when a build failed.

<!-- Presenter note: These are stdenv conventions, not primitive derivation behavior. -->

---

<!-- Source: ../03-derivations/01-gnu-hello/hello.nix#L1-L16 -->

# GNU Hello: the complete recipe

```nix
{ stdenv, fetchurl }:

let
  version = "2.12";
in
stdenv.mkDerivation {
  pname = "hello";
  inherit version;

  src = fetchurl {
    url = "https://ftp.gnu.org/gnu/hello/hello-${version}.tar.gz";
    sha256 = "1ayhp9v4m4rdhjmnl2bq3cibrbqqkgjbl3s7yk2nhlh8vj3ay16g";
  };

  doCheck = true;
}
```

<!-- Presenter note: The source hash is copied exactly from the canonical exercise. -->

---

<!-- _class: demo -->
<!-- Source: ../03-derivations/01-gnu-hello/README.md#build-gnu-hello---30-minutes -->

# Demo: build, run, inspect

From `03-derivations/01-gnu-hello/`:

```sh
nix flake show
nix build -L
./result/bin/hello
nix run -- --greeting="Hello, Gambiconf!"
nix log .#hello
```

Find `configure`, `make`, tests, and installation in the log.

<!-- Presenter note: A runtime argument changes behavior without changing the derivation. -->

---

<!-- _class: exercise -->
<!-- Source: ../03-derivations/01-gnu-hello/README.md#diagnose-a-deterministic-failure -->

# Exercise: fail in `postCheck`

Temporarily add inside `stdenv.mkDerivation`:

```nix
postCheck = ''
  echo "Deliberate workshop failure" >&2
  false
'';
```

Then:

```sh
nix build -L
nix log .#hello
```

Remove `postCheck` and rebuild before continuing.

<!-- Presenter note: The ordinary upstream tests pass before this deterministic failure. -->

---

<!-- Source: ../03-derivations/01-gnu-hello/README.md#follow-the-dependency-chain -->

# Build dependencies are not runtime references

```text
source + compiler + make + build scripts
                    |
                    v
             /nix/store/...-hello-2.12
                    |
                    v
         runtime references and closure
```

```sh
nix path-info --closure-size ./result
nix path-info --recursive ./result
```

The compiler can be required to build Hello without being in its runtime closure.

<!-- Presenter note: Connect this distinction back to the store module. -->

---

<!-- _class: demo -->
<!-- Source: ../03-derivations/01-gnu-hello/README.md#enter-the-build-environment -->

# Demo: enter the build environment

```sh
nix develop .#hello
type -a cc make
exit
```

This exposes the package's build environment without completing its normal build.

It does **not** mean "install Hello into my shell."

<!-- Presenter note: Module 04 will contrast this with a purpose-built devShell. -->

---

<!-- _class: section -->
<!-- Source: ../03-derivations/02-static-site/README.md#package-and-check-a-static-site---20-minutes -->

# Derivations can produce data

```nix
{ runCommand, jq }:

runCommand "training-site" { nativeBuildInputs = [ jq ]; } ''
  mkdir -p "$out"
  jq --exit-status --raw-output \
    --from-file ${./render.jq} ${./site.json} > "$out/index.html"
''
```

- `runCommand` uses a standard environment without a compiler.
- Local path interpolation declares the fixture and renderer as inputs.
- `jq` is a build-time tool.

<!-- Presenter note: This output is a directory of data, so nix run is not appropriate. -->

---

<!-- _class: exercise -->
<!-- Source: ../03-derivations/02-static-site/README.md#experiments -->

# Exercise: prove dependency isolation

From `03-derivations/02-static-site/`:

```sh
nix build -L
cat result/index.html
readlink result
```

Then try one failure at a time:

- Remove `jq` from `nativeBuildInputs`.
- Put malformed JSON in `site.json`.

Read the log, restore the file, and rebuild.

<!-- Presenter note: Host-installed jq does not rescue the sandboxed build. -->

---

<!-- Source: ../03-derivations/02-static-site/README.md#experiments -->

# Build success and checks answer different questions

```text
nix build
  Can the artifact be produced?

nix flake check -L
  Does the artifact satisfy the declared property?
```

The repository's `site-content` check asserts:

```sh
grep -F '<h1>Hello, Gambiconf!</h1>' ${site}/index.html
touch "$out"
```

Change the title: the package can build while the content check fails.

<!-- Presenter note: Restore the expected title and finish with a passing check. -->

---

<!-- _class: recap -->
<!-- Source: ../WORKSHOP.md#055-205---derivations-and-packaging -->

# Recap

- A Nix expression evaluates to a derivation value.
- A `.drv` records a build plan; realisation produces its output.
- `stdenv.mkDerivation` supplies conventional package phases.
- Build dependencies can be absent from the runtime closure.
- `nix develop .#hello` exposes a package build environment.
- `runCommand` is useful for small generated artifacts.
- Build logs and flake checks make failures observable.

```sh
cd 03-derivations/02-static-site
nix flake check -L
```

<!-- Presenter note: The package and generated-content check should both pass. -->

---

<!-- _class: section -->
<!-- Source: ../03-derivations/advanced-attributes.md#advanced-derivation-attributes -->

# Appendix: derivation controls

Use these when a concrete package requires them:

| Need | Mechanism |
|---|---|
| Multiple independently consumed results | `outputs` |
| Limit direct or closure references | `allowedReferences`, `allowedRequisites` |
| Pass large values outside the environment | `passAsFile` |
| Require a capable builder | `requiredSystemFeatures` |
| Verify fetched content | fixed-output derivation attributes |

Also see `__structuredAttrs` and per-output `outputChecks` in the canonical reference.

<!-- Presenter note: This is reference material, not part of the timed core lab. -->
