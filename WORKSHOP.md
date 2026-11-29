# Nix in Three Hours

This is the instructor-led core workshop for developers who are comfortable
with a Unix shell and code but are new to Nix. The numbered modules contain
additional reference material; follow only the links on this page during the
timed session.

## Outcomes

After the workshop, you should be able to:

1. Read the structure of a package recipe written in the Nix language.
2. Distinguish evaluation, derivation instantiation, and realisation.
3. Inspect a store path, its references, and its runtime closure.
4. Package upstream source and a local project with declared dependencies.
5. Use `callPackage`, a development shell, and a flake check.
6. Recognize a NixOS VM test and deploy a package as a NixOS service.
7. Switch between NixOS generations and roll back.

## Before the Clock Starts

Use the current [training VM](README.md#training-vm), booted with at least 2
GiB of memory. The image contains the pinned source and all core dependencies.

```sh
make run
ssh -p 2222 gambi@127.0.0.1
cd ~/nix-training
nix --version
```

The password is `gambi`. Keep every supplied `flake.lock`, do not run garbage
collection, and run commands from the directory named by each exercise. The VM
uses a disposable disk overlay, so exiting QEMU is the final reset mechanism.

## 0:00-0:10 - Build Before Theory

Complete [00 - Getting started](00-getting-started/README.md). Stop after the
small experiment; the Git note is reference material.

Checkpoint:

```sh
readlink -f result
```

The result must be a path under `/nix/store`. Be ready to identify the flake
input, lock file, selected package output, and `result` symlink.

## 0:10-0:40 - Read the Nix Language

Complete the [guided language lab](01-nix-language/workshop.md). Its purpose is
to make package expressions readable, not to survey every language feature.

Checkpoint: explain this expression as an outer function, a function call, and
an attribute-set argument:

```nix
{ stdenv, fetchurl }:
stdenv.mkDerivation {
  pname = "hello";
  version = "2.12";
  src = fetchurl { /* pinned source */ };
}
```

## 0:40-0:55 - Follow an Artifact into the Store

Complete the [core store lab](02-nix-store/README.md#15-minute-core-lab).

Checkpoint: distinguish a direct reference from the complete runtime closure,
and explain why a compiler can be needed to build a program without being
needed to run it.

## 0:55-2:05 - Derivations and Packaging

Work through the core path in [03 - Derivations](03-derivations/README.md):

| Time | Exercise | Focus |
|---|---|---|
| 0:55-1:05 | [Raw derivation](03-derivations/00-raw-derivation/README.md) | `.nix` to `.drv` to output |
| 1:05-1:35 | [GNU Hello](03-derivations/01-gnu-hello/README.md) | source, hash, stdenv phases, checks |
| 1:35-1:55 | [Static site](03-derivations/02-static-site/README.md) | local inputs and missing dependencies |
| 1:55-2:05 | [`callPackage`](06-nixpkgs/packaging.md#simplify-the-wrapper) | dependency injection and package check |

For every failure, read the first meaningful error and `nix log` before editing
another attribute. Restore each deliberate failure before continuing.

Checkpoint:

```sh
cd ~/nix-training/03-derivations/02-static-site
nix flake check -L
```

The package and its generated-content check must pass.

## 2:05-2:15 - Break and Buffer

Use this time for slower evaluations or to restore exercise files. Do not start
an optional module if the core package check is not passing.

## 2:15-2:25 - Development Environment

In the [plain development shell](04-shells/plain-flake-shell/README.md),
run the opening interactive block and the "Run a command without opening an
interactive shell" block. Skip its experiments unless time remains.

Checkpoint: explain the difference between `nix build`, `nix develop`, and
`nix develop .#hello`. An interactive shell is writable and can inherit host
state; it is not proof that a sandboxed package has declared every dependency.

## 2:25-2:30 - devenv Comparison

The instructor compares `04-shells/plain-flake-shell/devshell.nix` with
`04-shells/devenv-shell/devenv.nix`. Focus on packages, environment variables,
named scripts, and the startup hook. The devenv closure is not part of the
offline core image, so this is a code walkthrough unless it was prewarmed.

## 2:30-2:37 - NixOS Tests Use QEMU

Read `07-nixos/web-server/test.nix` with the instructor and identify its server,
client, readiness checks, and observable HTTP assertion. The instructor may run
`nix flake check -L` on a prewarmed Linux host with KVM. Do not run a nested VM
test inside the training guest.

## 2:37-3:00 - NixOS Service and Rollback

Complete the [web server lab](07-nixos/web-server/README.md). Keep its two
switches adjacent and use exactly `Version two` for the second title so both
states use the image's prebuilt closures.

Final checkpoint:

```text
site.json + render.jq
  -> package in /nix/store
  -> nginx document root
  -> NixOS system generation
  -> QEMU guest behavior
  -> rollback to the previous generation
```

Rollback changes the selected system generation. It does not revert the edited
workspace file or arbitrary mutable service data.

## Continue After the Workshop

- [Flake composition](05-flakes/composition/README.md)
- [`icat` dependency-debugging challenge](06-nixpkgs/icat/README.md)
- [NixOS VM testing](07-nixos/vm-testing.md)
- [Advanced derivation topics](03-derivations/README.md#extension-material)
- [Declarative infrastructure](08-declarative-infra/README.md)

## External References

- [Nix language basics](https://nix.dev/tutorials/nix-language)
- [Packaging existing software](https://nix.dev/tutorials/packaging-existing-software)
- [`callPackage`](https://nix.dev/tutorials/callpackage)
- [NixOS integration tests](https://nix.dev/tutorials/nixos/integration-testing-using-virtual-machines)
- [Reproducible Builds definition](https://reproducible-builds.org/docs/definition/)

Nix records and isolates build inputs, but it cannot by itself make a
nondeterministic upstream build bit-for-bit reproducible.
