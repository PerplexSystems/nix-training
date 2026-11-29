# Store Types & Store URLs

> "The store" is an interface. `/nix/store` on disk is just one implementation. Binary caches, remote machines, and daemons are stores too.

## Store types
| Type | URL example | Typical use |
|---|---|---|
| Local store | `local`, `/path/to/root` | direct access to `/nix/store` (root or single-user) |
| Local daemon store | `daemon`, `unix:///nix/var/nix/daemon-socket/socket` | normal multi-user installs go through `nix-daemon` |
| HTTP binary cache | `https://cache.nixos.org` | downloading prebuilt binaries |
| Local binary cache | `file:///srv/cache` | a cache in a local directory, e.g. for export |
| S3 binary cache | `s3://bucket?region=…` | self-hosted caches |
| SSH store (legacy) | `ssh://user@host` | substituter or remote builder via `nix-store --serve` |
| SSH store (`ssh-ng`) | `ssh-ng://user@host` | full remote store protocol |
| Local overlay *(exp.)* | `local-overlay://…` | a writable layer over a read-only lower store |
| Dummy | `dummy://` | a store with nothing in it, for evaluation-only testing |

## URL syntax
Settings go in query parameters:
```sh
nix path-info --store https://cache.nixos.org/ --json /nix/store/…-coreutils-9.1
nix copy --to 'ssh://machine.example.org?ssh-key=/path/to/key' ./result
```

## `auto` store selection
When no store is specified (`auto`), Nix picks the first match:
1. **local** `/nix/store`, if `/nix/var/nix` is writable by you
2. **daemon**, if `/nix/var/nix/daemon-socket/socket` exists
3. *(Linux only)* a chroot store at `~/.local/share/nix/root`
4. **local** `/nix/store` as the fallback

## See also
- [substituters.md](substituters.md): stores used as download sources
- [../03-derivations/distributed-builds.md](../03-derivations/distributed-builds.md): stores used as remote builders

---
Source: <https://nix.dev/manual/nix/2.35/store/types/index.html>
