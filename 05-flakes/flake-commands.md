# Flake References & `nix flake` Commands

> A **flakeref** says *where* a flake lives: `github:NixOS/nixpkgs/nixos-24.05`, `.`, `git+ssh://…`. You append `#attr` to pick an output. `nix flake …` subcommands create, inspect, lock, and update flakes.

## Flake reference syntax
Every URL-like ref also has an attribute-set form: `github:NixOS/nixpkgs` = `{ type = "github"; owner = "NixOS"; repo = "nixpkgs"; }`.

| Type | URL form | Example |
|---|---|---|
| `indirect` (registry) | `[flake:]<id>(/<ref-or-rev>)?` | `nixpkgs`, `nixpkgs/nixos-unstable` |
| `path` | `path:<path>` | `path:./sub/dir`, `/abs/dir` (outside git) |
| `git` | `git(+https\|+ssh\|+file):…?ref=&rev=` | `git+https://example.org/repo?dir=flake1&shallow=1` |
| `github` / `gitlab` / `sourcehut` | `<type>:<owner>/<repo>(/<ref-or-rev>)?` | `github:NixOS/nixpkgs/<commit>`, `gitlab:group%2Fsub/repo` |
| `tarball` | `https://…/x.tar.gz` or `tarball+https://…` | `https://github.com/NixOS/patchelf/archive/master.tar.gz` |
| `file` | `file+https://…` | a plain file |
| `mercurial` | `hg+https://…` | |

Common parameters: `dir=` (flake in a subdirectory), `ref=` (branch or tag), `rev=` (commit), `narHash=`, `host=` (self-hosted forges).

**Path-like refs:**
- `.`, `./foo`, `/abs/foo`. **The leading `./` is mandatory.** Plain `foo` is looked up in the registry.
- Inside a git repo, a path ref becomes `git+file:`, so only tracked files are visible. Uncommitted changes give a "dirty" warning.
- If there's no `flake.nix` in the directory, Nix searches upward, stopping at the git root, `/`, or a mount boundary.
- `github:` fetches a tarball: fast, but no incremental fetch. `git+…?shallow=1` is a good middle ground for big repos.

## Installables: `<flakeref>#<attrpath>`
```sh
nix build github:NixOS/nixpkgs#hello
nix build .#packages.x86_64-linux.default   # == nix build .#default == nix build
nix run nixpkgs#hello -- --greeting "hi"
nix run github:NixOS/nixpkgs/nixpkgs-unstable#hello
nix develop .#ci
```

## `nix flake` subcommands
| Command | Does |
|---|---|
| `nix flake init [-t template]` / `new <dir>` | scaffold from a template |
| `nix flake show` | tree of outputs |
| `nix flake metadata` (`info`) | the resolved ref, revision, and lock graph |
| `nix flake check` | evaluate everything and run `checks` |
| `nix flake lock` | add missing lock entries |
| `nix flake update [input…]` | bump inputs (replaces the deprecated `--update-input` / `--recreate-lock-file`) |
| `nix flake archive` | copy the flake + all inputs to a store (e.g. a cache) |
| `nix flake prefetch` / `prefetch-inputs` | download sources ahead of time |
| `nix flake clone` | clone the flake's repo |

Useful flags (on most commands): `--override-input nixpkgs github:NixOS/nixpkgs/<rev>`, `--no-write-lock-file`, `--commit-lock-file`, `--inputs-from <flake>`, `--impure`, `--offline`, `--refresh`.

## See also
- [flake-schema.md](flake-schema.md)
- [../01-nix-language/builtins.md](../01-nix-language/builtins.md): `builtins.getFlake`, `fetchTree`

---
Sources:
- <https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-flake.html>
- <https://nix.dev/concepts/flakes.html>
