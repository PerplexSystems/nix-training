# 03 · Derivations

> A derivation can be thought of as a pure function that produces new store objects from existing store objects.
>
> Derivations are implemented as operating system processes that run in a sandbox. This sandbox by default only allows reading from store objects specified as inputs, and only allows writing to designated outputs to be captured as store objects.
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

In plain words: a derivation is a build recipe that Nix runs in isolation. A Nix expression evaluates to a derivation, which is written to the store as a `.drv` file. Then Nix **realises** it:

> Ensure a store path is valid.
>
> This can be achieved by:
>
> - Fetching a pre-built store object from a substituter
> - Building the corresponding store derivation
> - Delegating to a remote machine and retrieving the outputs
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

In other words, `nix build` either downloads the result or builds it.

```
 .nix ──evaluate──▶ derivation ──instantiate──▶ /nix/store/…-foo.drv ──realise──▶ /nix/store/…-foo
 (module 01)                                          (module 02)
```

**Prerequisites:** [01 · Language](../01-nix-language/README.md), [02 · Store](../02-nix-store/README.md)

## Core workshop path

Read [derivations.md](derivations.md) through the evaluation, instantiation,
and realisation distinction, then run these standalone flakes in order using
their supplied locks.

| Exercise | Time | Result |
|---|---|---|
| [00 · Raw derivation](00-raw-derivation/README.md) | 10 min | Inspect a `.drv` and build a text file |
| [01 · GNU Hello](01-gnu-hello/README.md) | 30 min | Compile, check, inspect, and debug an executable |
| [02 · Static site](02-static-site/README.md) | 20 min | Package local data and verify generated HTML |
| [`callPackage` refactor](../06-nixpkgs/packaging.md#simplify-the-wrapper) | 10 min | Let nixpkgs inject recipe dependencies |

From the raw-derivation directory:

```sh
nix derivation show
nix build -L
cat result
```

For failures, use `nix build -L`, then `nix log` on the failed or named
derivation. Change one input at a time and restore deliberate failures before
continuing.

## Extension material

These topics are intentionally outside the three-hour workshop:

1. [Advanced attributes](advanced-attributes.md): output checks, structured
   attributes, fixed-output and content-addressed derivations.
2. [Import from derivation](import-from-derivation.md): evaluation that waits
   on builds and its performance cost.
3. [Distributed builds](distributed-builds.md): remote builders and
   `max-jobs` versus `cores`.
4. [Debugging](debugging.md): evaluation tracing and preserving failed build
   directories.

[Module 06](../06-nixpkgs/README.md) continues with overrides, overlays, and an
optional dependency-debugging package after the core `callPackage` refactor.

**Next:** [04 · Shells](../04-shells/README.md) shows how to use derivations as development environments.

---
Sources:
- <https://nix.dev/manual/nix/2.35/language/derivations.html>
- <https://nix.dev/manual/nix/2.35/language/advanced-attributes.html>
- <https://nix.dev/manual/nix/2.35/language/import-from-derivation.html>
- <https://nix.dev/manual/nix/2.35/advanced-topics/distributed-builds.html>
- <https://nix.dev/manual/nix/2.35/advanced-topics/cores-vs-jobs.html>
- <https://nixos-and-flakes.thiscute.world/best-practices/debugging>
