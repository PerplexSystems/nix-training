# Store Objects

> A store object is **a file system object plus a set of references** (store paths) to other store objects. Together, the references form an immutable, closed dependency graph.

## Key concepts
- **References** are edges in a directed graph. Apart from *self-references*, the graph is acyclic (a DAG).
- **Requisites (the closure):** everything reachable by following references transitively. This is what you copy or deploy.
- **Referrers:** the objects that point *to* this one, found by reversing the edges.
- Intrinsic vs extrinsic:
  - references are **intrinsic**: part of the object itself
  - requisites are *almost* intrinsic: they depend on which store resolves each path
  - referrers are **extrinsic**: they depend entirely on what else is in the store
- **Immutability:** once created, a store object and everything it references never change.
- **Closure property:** a store may hold an object only if it also holds everything that object references.

```sh
nix-store --query --references   /nix/store/…-hello   # direct refs
nix-store --query --requisites   /nix/store/…-hello   # closure
nix-store --query --referrers    /nix/store/…-glibc   # who uses me
nix path-info -rsSh nixpkgs#hello                      # closure + sizes
```

## Content-addressed store objects
Unless an object is *input-addressed* (see [../03-derivations/](../03-derivations/README.md)), its store path digest is computed **only** from:
1. the FSO (hashed first, with an FSO method),
2. its references (other objects by store path),
3. the store directory, and
4. the name.

**Self-references** can't be written as the object's own path, since the path isn't known yet. Instead, every occurrence of the path is replaced with a sentinel before hashing. At creation time, a provisional "scratch" path is what gets replaced. A well-behaved build gives identical normalized data no matter which scratch path was chosen.

| Method | FSO hashing | References allowed? |
|---|---|---|
| Flat | flat | none |
| Text | flat | other objects yes, self no. Mainly used for `.drv` files. |
| NAR | NAR | both kinds, if the hash is SHA-256 |
| Git *(experimental)* | git | none, SHA-1 only |

## See also
- [file-system-objects.md](file-system-objects.md)
- [store-paths.md](store-paths.md)
- [profiles-and-gc.md](profiles-and-gc.md): closures decide what the GC keeps

---
Sources:
- <https://nix.dev/manual/nix/2.35/store/store-object.html>
- <https://nix.dev/manual/nix/2.35/store/store-object/content-address.html>
