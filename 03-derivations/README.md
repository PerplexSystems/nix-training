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
```sh
nix repl
nix-repl> d = derivation { name = "hi"; system = builtins.currentSystem; builder = "/bin/sh"; args = [ "-c" "echo hi > $out" ]; }
nix-repl> d.drvPath
nix-repl> :b d
```

**Next:** [04 · Shells](../04-shells/README.md) shows how to use derivations as development environments.

---
Sources:
- <https://nix.dev/manual/nix/2.34/language/derivations.html>
- <https://nix.dev/manual/nix/2.34/language/advanced-attributes.html>
- <https://nix.dev/manual/nix/2.34/language/import-from-derivation.html>
- <https://nix.dev/manual/nix/2.34/advanced-topics/distributed-builds.html>
- <https://nix.dev/manual/nix/2.34/advanced-topics/cores-vs-jobs.html>
- <https://nixos-and-flakes.thiscute.world/best-practices/debugging>
