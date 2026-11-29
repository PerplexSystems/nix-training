# 02 · The Nix Store

> The Nix store is an abstraction to store immutable file system data (such as software packages) that can have dependencies on other such data.
>
> — [Nix Reference Manual 2.35, Nix Store](https://nix.dev/manual/nix/2.35/store/index.html)

In plain words: a place where build results are kept read-only, together with a record of which results need which others. The familiar `/nix/store` directory is one kind of store; binary caches and remote machines are others. Terms such as *store path*, *reference* and *closure* are defined in the [glossary](../GLOSSARY.md).

**Prerequisite:** [01 · The Nix Language](../01-nix-language/README.md)

Start with what you can see from the command line:

1. [store-paths.md](store-paths.md): `/nix/store/<digest>-<name>` and why the store dir matters
2. [store-objects.md](store-objects.md): references, closures, immutability
3. [profiles-and-gc.md](profiles-and-gc.md): generations, atomic rollbacks, garbage collection
4. [substituters.md](substituters.md): serving and consuming binaries over HTTP and SSH

Then go deeper into the model:

5. [file-system-objects.md](file-system-objects.md): files, directories, and symlinks; flat vs NAR hashing
6. [store-types.md](store-types.md): local, daemon, HTTP, S3, SSH stores; URL syntax; `auto`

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
- <https://nix.dev/manual/nix/2.35/store/index.html>
- <https://nix.dev/manual/nix/2.35/package-management/index.html>
