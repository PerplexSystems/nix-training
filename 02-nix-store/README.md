# 02 · The Nix Store

The Nix store is an abstraction for **immutable file system data that can depend on other such data**. The familiar `/nix/store` directory is one kind of store. Binary caches, remote machines, and daemons are others.

**Prerequisite:** [01 · The Nix Language](../01-nix-language/README.md)

## 15-minute core lab

From `00-getting-started/`:

```sh
nix build
readlink -f result
nix path-info --closure-size ./result
nix store ls ./result/bin
nix-store --query --references ./result
nix path-info --recursive ./result
nix-store --query --roots "$(readlink -f result)"
```

Follow the observations in this order:

1. `result` is a convenient symlink; the realised output is an immutable store
   object.
2. Direct references are other store paths mentioned by that output.
3. The runtime closure is the output plus every transitively referenced store
   object needed to use it.
4. The closure size approximates what must already exist or be transferred to
   deploy that output to an empty compatible store.
5. A GC root keeps an object, and therefore its reachable closure, alive.

Build-time and runtime closures differ. A compiler can be required to build
GNU Hello without being referenced by the installed executable. Module 03 will
enter the build environment separately and compare it with the program's
runtime output.

When Nix realises a derivation, it checks the local store, then configured
substituters such as a binary cache, before building missing outputs. A cache
serves already-built store objects; it is not a remote machine executing the
build.

The `nix-store` queries above are low-level inspection tools; builds and
dependency selection throughout this course use the flake CLI. Do not run
garbage collection in the workshop image because it contains the offline
exercise closures.

Checkpoint: point to the output path, one direct reference, the complete
runtime closure, and the root that keeps the output alive.

## Extended reading order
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
