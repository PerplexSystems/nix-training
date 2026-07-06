# Flakes: What & Why

> A flake is a source tree with a `flake.nix` at its root. That file declares **inputs** (dependencies) and **outputs** (packages, shells, modules, …) with a standard structure, and a `flake.lock` pins every input. Think `Cargo.toml` + `Cargo.lock` for Nix.

## Key concepts
- **`flake.nix`** is like `package.json`: it describes dependencies and what the project provides.
- **`flake.lock`** is like `package-lock.json`: it pins exact revisions and NAR hashes of every input, transitively. It is created automatically on the first `nix` command.
- **Pure by default:** no `NIX_PATH`, no `builtins.currentSystem`, no reading files outside the flake. You pass `--impure` to opt out.
- **Git-aware:** only **tracked** files are visible. Run `git add` on new files, or Nix won't see them.
- The **registry** maps short names to flake refs (`nixpkgs` → `github:NixOS/nixpkgs/nixpkgs-unstable`). Manage it with `nix registry`, or on NixOS with `nix.registry`.
- It is still **experimental** (it arrived in Nix 2.4). Enable it with:

```
# nix.conf
experimental-features = nix-command flakes
# NixOS / Home Manager
nix.settings.experimental-features = [ "nix-command" "flakes" ];
```

## Classic CLI → new CLI
| Classic | Flakes / new CLI | Notes |
|---|---|---|
| `nix-channel` | `inputs` in `flake.nix`, plus `nix registry` for interactive use | no global mutable state |
| `nix-env` | `nix profile` | `nix-env` is discouraged either way; prefer declarative config |
| `nix-shell` | `nix develop` / `nix shell` / `nix run` | see [../04-shells/](../04-shells/README.md) |
| `nix-build` | `nix build` | |
| `nix-collect-garbage -d` | *(no full equivalent)* `nix store gc` | `nix store gc` doesn't prune generations |

## Trade-offs (per nix.dev)
**Pros**
- A standard entrypoint that is easy to consume: `nix run github:owner/repo`.
- Lock files and pure evaluation push you toward reproducibility.
- Evaluation caching, and only tracked files are copied, which avoids spurious rebuilds.

**Cons**
- **Flakes take no parameters**, so `system` must be spelled out. Helpers like `flake-utils` and `flake-parts` exist for this.
- The whole flake dir is copied to the store, which is slow for huge repos.
- Inputs follow *their* lock files by default, which can mean duplicate or outdated nixpkgs unless you use `follows`.
- Inputs are fetched eagerly, even ones you don't use.
- It remains experimental. The design is contested (RFC 49 was withdrawn, and forks like Lix and Determinate take different stances).

**Alternatives:** `npins` or plain fetchers for pinning; keeping flakes as a *thin wrapper* over plain Nix files; `flake-compat` for non-flake users.

## See also
- [flake-schema.md](flake-schema.md): writing a `flake.nix`
- [flake-commands.md](flake-commands.md): flake refs and `nix flake …`

---
Sources:
- <https://nix.dev/concepts/flakes.html>
- <https://nixos-and-flakes.thiscute.world/nixos-with-flakes/introduction-to-flakes>
