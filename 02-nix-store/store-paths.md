# Store Paths

> A store path is an opaque, unique ID for exactly one store object: a 20-byte digest plus a human-readable name, rendered under the store directory.

## Anatomy
```
/nix/store/q06x3jll2yfzckz2bzqak089p43ixkkq-firefox-33.1
|--------| |------------------------------| |----------|
store dir   digest (Nix32: 20 bytes → 32 chars)   name
```
- You can only get a store path by **adding** or **building** a store object. You can't invent one.
- How the digest is computed depends on the kind of path (content-addressed or input-addressed). Treat it as opaque.
- Nix32 is Nix's base-32 variant. That's why hashes never contain `e`, `o`, `u`, or `t`.

## The store directory matters
- Usually `/nix/store`, but in principle it can be anything, and **it is part of the digest**.
- Files inside a store object often embed other store paths, and programs read them at runtime. Referential integrity therefore holds only within one store directory.
- So you can copy an object to another store **only if** the store directories match, **or** the object has no references.
- You can't just search-and-replace `/nix/store` in binaries, because that breaks offsets and checksums. Moving to a different store dir means **rebuilding** everything.

## Examples
```sh
nix eval --raw nixpkgs#hello.outPath   # the store path of a package
nix path-info nixpkgs#hello            # same, after realising it
nix store ls -lR $(nix eval --raw nixpkgs#hello.outPath)
```

## See also
- [store-objects.md](store-objects.md)
- [../01-nix-language/strings.md](../01-nix-language/strings.md): how a store path turns up in a string

---
Source: <https://nix.dev/manual/nix/2.35/store/store-path.html>
