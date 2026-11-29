# Profiles, Generations & Garbage Collection

> Profiles are symlink chains into the store. Switching the top symlink is atomic, which gives you rollbacks for free. The GC deletes anything no root can reach.

## Profiles & user environments
- A **user environment** is a store object: a tree of symlinks to the packages you "installed", such as `/nix/store/…-user-env/bin/svn`.
- Every change (`nix-env -i`, `nix profile install`, …) builds a **new** user environment and a new **generation** link:

```
/nix/var/nix/profiles/
  default-42-link -> /nix/store/0c1p…-user-env
  default-43-link -> /nix/store/3aw2…-user-env
  default         -> default-43-link        # ← flipping this is atomic
~/.nix-profile    -> /nix/var/nix/profiles/default   # on your PATH
```

- Since only a symlink changes, **upgrades are atomic** and old packages are never touched.

```sh
nix-env --rollback                   # default -> previous generation
nix-env --switch-generation 43
nix-env --list-generations
nix-env --switch-profile /nix/var/nix/profiles/my-profile
nix-env -p /nix/var/nix/profiles/other --install --attr nixpkgs.subversion
```
⚠️ If you keep profiles outside `/nix/var/nix/profiles`, they may **not be GC roots**.

## Garbage collection
- Uninstalling or upgrading never deletes anything from the store. It only creates a new generation.
- The GC removes every store path that **no GC root** (every generation of every profile, `result` symlinks, running processes, …) reaches.
- Old generations keep their packages alive, so delete generations first:

```sh
nix-env --delete-generations old        # or: 10 11 14, or: 14d
nix-store --gc --print-dead             # dry run
nix-store --gc                          # collect
nix-collect-garbage -d                  # delete old gens of ALL profiles, then GC
```

### Tuning (`nix.conf`)
- `keep-derivations = true` (default) keeps the `.drv` files of live outputs.
- `keep-outputs = false` (default). Set it to `true` while developing, so build-time dependencies survive GC and rebuilds stay fast.

## See also
- [store-objects.md](store-objects.md): closures decide reachability
- [../07-nixos/](../07-nixos/README.md): NixOS system generations use the same mechanism

---
Sources:
- <https://nix.dev/manual/nix/2.35/package-management/index.html>
- <https://nix.dev/manual/nix/2.35/package-management/profiles.html>
- <https://nix.dev/manual/nix/2.35/package-management/garbage-collection.html>
