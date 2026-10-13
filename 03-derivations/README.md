# 03 · Derivations

A **derivation** is the bridge between the language and the store. A Nix expression evaluates to a derivation, which is written to the store as a `.drv` file. **Realising** it runs a sandboxed builder whose outputs become new store objects, or downloads those outputs from a substituter.

```
 .nix ──evaluate──▶ derivation ──instantiate──▶ /nix/store/…-foo.drv ──realise──▶ /nix/store/…-foo
 (module 01)                                          (module 02)
```

**Prerequisites:** [01 · Language](../01-nix-language/README.md), [02 · Store](../02-nix-store/README.md)

## Reading order
1. [derivations.md](derivations.md): `name`/`system`/`builder`, outputs, and how attributes become env vars
2. [advanced-attributes.md](advanced-attributes.md): output checks, structured attrs, fixed-output and content-addressed derivations
3. [import-from-derivation.md](import-from-derivation.md): when evaluation waits on a build, and why that hurts
4. [distributed-builds.md](distributed-builds.md): remote builders, `max-jobs` vs `cores`
5. [debugging.md](debugging.md): `--show-trace`, `nix repl`, tracing, and keeping failed builds

## Try it

Run these standalone flakes in order, using their supplied locks:

| Exercise | Time | Result |
|---|---|---|
| [00 · Raw derivation](00-raw-derivation/README.md) | 5 min | A text file built by a declared Bash |
| [01 · GNU Hello](01-gnu-hello/README.md) | 10–15 min | A compiled and checked executable |
| [02 · Static site](02-static-site/README.md) | 5–10 min | HTML generated from local JSON |

From the raw-derivation directory:

```sh
nix derivation show
nix build -L
cat result
```

Keep advanced attributes, IFD and distributed builds as reference or extension material after the core exercises. [Module 06](../06-nixpkgs/README.md) deepens the packaging model with `callPackage` and an optional `icat` challenge from nix.dev.

**Next:** [04 · Shells](../04-shells/README.md) shows how to use derivations as development environments.

---
Sources:
- <https://nix.dev/manual/nix/2.34/language/derivations.html>
- <https://nix.dev/manual/nix/2.34/language/advanced-attributes.html>
- <https://nix.dev/manual/nix/2.34/language/import-from-derivation.html>
- <https://nix.dev/manual/nix/2.34/advanced-topics/distributed-builds.html>
- <https://nix.dev/manual/nix/2.34/advanced-topics/cores-vs-jobs.html>
- <https://nixos-and-flakes.thiscute.world/best-practices/debugging>
