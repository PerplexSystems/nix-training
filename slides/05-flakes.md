---
marp: true
theme: nix-training
paginate: true
size: 16:9
title: "05 - Flakes in depth"
description: "Inputs, lock graphs, output schemas, composition, and flake checks"
---

<!-- _class: title -->
<!-- Source: ../05-flakes/README.md#05-flakes-in-depth -->

# 05 - Flakes in depth

## Pin dependencies, publish outputs, compose projects

<!-- Presenter: Connect the flake interface used since module 00 to dependency maintenance. -->

---

<!-- _class: section -->
<!-- Source: ../05-flakes/flake-schema.md#writing-flakenix-inputs-outputs-lock-file -->

# One contract, two directions

```nix
{
  inputs.nixpkgs.url =
    "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

  outputs = { self, nixpkgs }: {
    packages.x86_64-linux.default =
      nixpkgs.legacyPackages.x86_64-linux.hello;
  };
}
```

- `inputs`: dependencies Nix resolves and locks
- `outputs`: values and artifacts consumers can address
- `self`: this flake's source and outputs

<!-- Presenter: Inputs enter the output function; its result is the public interface. -->

---

<!-- Source: ../05-flakes/flake-schema.md#flakelock -->

# The lock file is a graph

```text
root
|-- nixpkgs -> locked revision + NAR hash
`-- site
    `-- nixpkgs -> follows root/nixpkgs
```

- `original`: the requested reference
- `locked`: the resolved immutable source
- `inputs`: edges to other nodes
- The consumer lock governs its complete dependency graph

`nix flake lock` fills missing entries. `nix flake update nixpkgs` requests an update.

<!-- Presenter: A lock is not a flat dependency list; follows rewires an edge. -->

---

<!-- _class: section -->
<!-- Source: ../05-flakes/flakes-concepts.md#key-concepts -->

# Pure evaluation has boundaries

- No ambient `NIX_PATH`
- No `builtins.currentSystem`
- No reading outside the flake source
- `--impure` is an explicit escape hatch

Inside a Git worktree, the flake source includes only tracked files.

```sh
git add new-package.nix
nix flake show
```

If Nix says a new file is missing, check Git visibility before debugging the expression.

<!-- Presenter: Purity constrains evaluation inputs; it does not make every build reproducible. -->

---

<!-- Source: ../05-flakes/flake-schema.md#common-output-attributes -->

# Schema carries the system dimension

```text
packages.<system>.<name>   nix build .#name
apps.<system>.<name>       nix run .#name
devShells.<system>.<name>  nix develop .#name
checks.<system>.<name>     nix flake check
nixosConfigurations.<host>
```

```nix
forAllSystems = nixpkgs.lib.genAttrs [
  "x86_64-linux"
  "aarch64-linux"
  "aarch64-darwin"
];
```

Generating keys does not cross-compile. Each build still needs a suitable builder.

<!-- Presenter: Flakes take no system parameter, so system-specific outputs name it in the schema. -->

---

<!-- _class: exercise -->
<!-- Source: ../05-flakes/composition/README.md#follow-the-graph -->

# Compose outputs, share inputs

```nix
inputs.site = {
  url = "path:./site";
  inputs.nixpkgs.follows = "nixpkgs";
};

packages = forAllSystems (system: {
  default = site.packages.${system}.default;
});
```

- The consumer reuses the producer's package output
- `follows` makes both flakes use the root nixpkgs node
- The producer remains independently usable with its own lock

<!-- Presenter: Ask learners which lock controls the site when it is consumed here. -->

---

<!-- _class: demo -->
<!-- Source: ../05-flakes/composition/README.md#compose-two-flakes-15-20-minutes -->

# Inspect, build, then break the check

```sh
cd 05-flakes/composition
nix flake metadata
nix flake show
nix build
nix run
nix flake check -L
```

Then change the title in `site/site.json`.

- `metadata`: resolved reference and lock graph
- `show`: output schema
- `check`: content contract; the changed heading must fail

Repair the expected heading, rerun the check, then restore both edits.

<!-- Presenter: Treat the failure as evidence that the consumer validates the producer's output. -->

---

<!-- _class: recap -->
<!-- Source: ../05-flakes/README.md#reference-order -->

# Flake operating model

1. Declare dependency references in `inputs`.
2. Commit and review `flake.lock` as a graph.
3. Publish conventional, system-indexed outputs.
4. Compose outputs directly; use `follows` deliberately.
5. Use `metadata`, `show`, and `check` for different questions.

Keep early wrappers thin. Package recipes remain ordinary Nix functions.

<!-- Presenter: Transition to nixpkgs: the next module focuses on those package functions. -->
