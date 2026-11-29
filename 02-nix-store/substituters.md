# Substituters: Sharing a Store over HTTP or SSH

> A substituter is a store Nix checks for a prebuilt path *before* building it. `cache.nixos.org` is one, and you can run your own over HTTP or SSH.

## How substitution works
To realise path `P`, Nix asks each substituter in `substituters` (ordered by priority) whether it has `P`. If one does, Nix downloads it. If none do, **Nix builds from source**. The check is a request for `https://cache/<hash>.narinfo`.

The commands below are quoted from the manual, which uses the classic `nix-env` CLI. With flakes, `nix shell nixpkgs#nix-serve` replaces `nix-env -iA nixpkgs.nix-serve`, and `nix build --substituters …` replaces `nix-env -iA … --substituters …`.

## Over HTTP: `nix-serve`
```sh
# server
nix-env -iA nixpkgs.nix-serve     # or: nix shell nixpkgs#nix-serve
nix-serve -p 8080

# client sanity check
curl http://avalon:8080/nix-cache-info
# StoreDir: /nix/store
# WantMassQuery: 1
# Priority: 30

# one-off use
nix-env -iA nixpkgs.firefox --substituters http://avalon:8080/
```
Permanent use, in `nix.conf`:
```
substituters = http://avalon:8080/ https://cache.nixos.org/
```
`nix copy --to file:///…` or `s3://…` writes a binary cache and creates `nix-cache-info` automatically.

## Over SSH
```sh
nix-env -iA nixpkgs.firefox --substituters ssh://alice@avalon
nix-store --realise /nix/store/…-firefox --substituters ssh://alice@avalon
nix-copy-closure --from alice@avalon /nix/store/…-firefox   # equivalent
```
- You can't type a passphrase interactively, so load the key with `ssh-add` first.
- **Locking down the server** gives a read-only, store-only account:

```
Match User nix-ssh
  AllowAgentForwarding no
  AllowTcpForwarding no
  PermitTTY no
  PermitTunnel no
  X11Forwarding no
  ForceCommand nix-store --serve
Match All
```
Or on NixOS:
```nix
nix.sshServe.enable = true;
nix.sshServe.keys = [ "ssh-ed25519 AAAA… bob@example.org" ];
```

## Gotchas
- Real deployments should **sign** paths and set `trusted-public-keys`. See [../08-declarative-infra/binary-cache-server.md](../08-declarative-infra/binary-cache-server.md).
- Untrusted users can only add substituters that are listed in `trusted-substituters`.

## See also
- [store-types.md](store-types.md): every store URL can act as a substituter

---
Sources:
- <https://nix.dev/manual/nix/2.35/package-management/binary-cache-substituter.html>
- <https://nix.dev/manual/nix/2.35/package-management/ssh-substituter.html>
