# 02 · The Nix Store

The Nix store is an abstraction for **immutable file system data that can depend on other such data**. The familiar `/nix/store` directory is one kind of store. Binary caches, remote machines, and daemons are others.

**Prerequisite:** [01 · The Nix Language](../01-nix-language/README.md)

## Inspect something you already built

From `00-getting-started/`:

```sh
nix build
readlink result
nix path-info --closure-size ./result
nix store ls ./result/bin
nix-store --query --references ./result
```

The result is immutable and references other store objects. The `nix-store` query is a low-level inspection tool; builds and dependency selection throughout this course use the flake CLI. Do not collect the workshop's preloaded dependencies while following the exercises.

## Reading order
The store model, bottom-up:
1. [file-system-objects.md](file-system-objects.md): files, directories, and symlinks; flat vs NAR hashing
2. [store-objects.md](store-objects.md): FSO + references, closures, immutability, content addressing
3. [store-paths.md](store-paths.md): `/nix/store/<digest>-<name>` and why the store dir matters
4. [store-types.md](store-types.md): local, daemon, HTTP, S3, SSH stores; URL syntax; `auto`

Using the store day to day:

5. [profiles-and-gc.md](profiles-and-gc.md): generations, atomic rollbacks, garbage collection
6. [substituters.md](substituters.md): serving and consuming binaries over HTTP and SSH

## Mental model
```
file system object ──(+ references)──▶ store object ──(hash)──▶ store path
                                             │
                                  closure = all requisites
                                             │
                         profiles/GC roots ──┴──▶ what stays alive
```

**Next:** [03 · Derivations](../03-derivations/README.md) covers how new store objects get *built*.

---
Sources:
- <https://nix.dev/manual/nix/2.34/store/index.html>
- <https://nix.dev/manual/nix/2.34/package-management/index.html>
