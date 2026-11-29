# Writing `flake.nix`: Inputs, Outputs, Lock File

> `flake.nix` is an attribute set with `description`, `inputs`, `outputs` (a function of the resolved inputs), and optionally `nixConfig`.

## Minimal flake

You first used this shape in [module 00](../00-getting-started/README.md). The [composition exercise](composition/README.md) provides a complete locked multi-system version with a producer input and a check.
```nix
{
  description = "My example flake";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs?ref=nixos-unstable";

  outputs = { self, nixpkgs }: {
    packages.x86_64-linux = {
      hello   = nixpkgs.legacyPackages.x86_64-linux.hello;
      default = self.packages.x86_64-linux.hello;
    };
  };
}
```

## Top-level attributes
| Attr | Meaning |
|---|---|
| `description` | a one-line summary |
| `inputs` | name → flake ref (see [flake-commands.md](flake-commands.md)) |
| `outputs` | a function `{ self, <inputs>… }: { … }` returning an attribute set |
| `nixConfig` | `nix.conf` settings. Without `accept-flake-config`, only a safe subset applies automatically (`bash-prompt*`, `flake-registry`, `commit-lock-file-summary`). |

## Inputs
```nix
inputs = {
  nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  home-manager = {
    url = "github:nix-community/home-manager";
    inputs.nixpkgs.follows = "nixpkgs";   # reuse OUR nixpkgs; avoids duplicates
  };
  grcov = { url = "github:mozilla/grcov"; flake = false; };   # non-flake source
};
inputs.self.submodules = true;   # self-attributes: fetch submodules/LFS for consumers
```
- If an input is listed only as an `outputs` argument, it is an implicit registry lookup (`type = "indirect"`).
- Each input arrives as its outputs **plus metadata**: `outPath` (so `import nixpkgs` works), `rev`, `revCount`, `lastModified`, `lastModifiedDate`, `narHash`.
- `self` is this flake: its outputs and its source tree (`src = self;`).
- `follows` paths are `/`-separated from the root: `inputs.nixops.inputs.nixpkgs.follows = "dwarffs/nixpkgs"`.

## Common output attributes
These are the conventions `nix build/run/develop/flake check` understand. `<system>` is e.g. `x86_64-linux`.
```
packages.<system>.<name>            # nix build .#name   (default → nix build)
apps.<system>.<name>                # nix run .#name     ({ type = "app"; program = "…"; })
devShells.<system>.<name>           # nix develop .#name
checks.<system>.<name>              # nix flake check
formatter.<system>                  # nix fmt
legacyPackages.<system>             # nixpkgs-style nested sets
overlays.<name>                     # final: prev: { … }
nixosModules.<name>                 # NixOS modules
nixosConfigurations.<host>          # nixos-rebuild --flake .#host
templates.<name>                    # nix flake init -t
```
Flakes have no `system` argument, so you generate per-system outputs yourself. The exercises use `nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ] (system: …)`. The root maintenance flake uses flake-parts. `builtins.currentSystem` is not available in pure evaluation.

## `flake.lock`
- JSON describing a **graph** of nodes: `root` → inputs → their inputs…
- Each node has `original` (what you wrote), `locked` (the exact `rev` + `narHash`, …), `inputs` (edges), and `flake` (true/false).
- If an up-to-date lock exists, the dependencies' own lock files are ignored. When *generating* a lock, their locks are used as defaults.
- `narHash` allows inputs to be **substituted from a binary cache**.
- Cycles are possible, broken with `inputs.b.inputs.a.follows = "";`.

## See also
- [flakes-concepts.md](flakes-concepts.md)
- [../04-shells/nix-shell-vs-nix-develop.md](../04-shells/nix-shell-vs-nix-develop.md): `devShells`
- [../07-nixos/configuration.md](../07-nixos/configuration.md): `nixosConfigurations`

---
Source: <https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-flake.html> (sections "Flake format", "Flake inputs", "Lock files"). Output conventions are summarised from `nix flake check`.
