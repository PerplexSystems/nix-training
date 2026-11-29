# File System Objects (FSOs)

> Nix sees the file system in a deliberately simple way: files, directories, and symlinks. Nothing else. That simplicity is what makes hashing them reproducible.

## Key concepts
An FSO is exactly one of:
- **Regular file:** bytes plus a single *executable* bit
- **Directory:** a map from names to child FSOs
- **Symlink:** an arbitrary target string. Nix gives it no meaning of its own.

Nix ignores **everything else**: owners, permissions beyond `+x`, timestamps, hard links, and xattrs. FSOs form a tree, and a single bare file or symlink can be a root.

```
├── bin
│   └── hello: 35 KB, executable: true
└── share/man/man1/hello.1.gz: 790 B, executable: false
```

## Content-addressing FSOs
To get a content address, you serialize the FSO and hash it. The methods differ in how they serialize.

| Method | How | Notes |
|---|---|---|
| **Flat** | hash the raw bytes of a single file | Matches `sha256sum`. Only valid for one non-executable file. |
| **NAR** (Nix ARchive) | canonical serialization of any tree, then hash | This is the default for directories. |
| **Git** *(experimental: `git-hashing`)* | a Merkle DAG of blobs and trees, like Git | A bare executable or symlink root can't be encoded, so that is an error. |

### Why not tar or zip?
- They are **not canonical**: padding and entry order vary, so the same tree could get different hashes.
- They store **extra metadata** like timestamps, which would make "equal" trees hash differently across machines.
- Tar also has limits on long names and huge files.

NAR fixes all of this: one tree has exactly one serialization.

## See also
- [store-objects.md](store-objects.md): an FSO plus its references makes a store object
- [store-paths.md](store-paths.md): where the hash ends up

---
Sources:
- <https://nix.dev/manual/nix/2.35/store/file-system-object.html>
- <https://nix.dev/manual/nix/2.35/store/file-system-object/content-address.html>
