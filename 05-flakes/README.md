# 05 · Flakes in depth

You have used flakes since [module 00](../00-getting-started/README.md). Now maintain their dependency graph and compose their outputs.

**Prerequisites:** [01 · Language](../01-nix-language/README.md), [03 · Derivations](../03-derivations/README.md), [04 · Development shells](../04-shells/README.md).

## Extended workshop

The three-hour core introduces inputs, locks, packages, shells, checks, and
NixOS configurations where they are used. This composition exercise is a
15-20-minute follow-up rather than part of the timed core.

Work through the standalone [composition example](composition/README.md), 15–20 minutes:

1. Inspect the dependency graph with `nix flake metadata`.
2. Consume the bundled static-site flake through an input.
3. Use `follows` to share nixpkgs.
4. Build a package, run an app and execute a content check.
5. Change the page and repair a failing check.
6. Optionally update one input, inspect the lock diff and restore it.

## Reference order

1. [flake-schema.md](flake-schema.md): output conventions, systems, inputs and the lock graph.
2. [flake-commands.md](flake-commands.md): references, updates, archives and command selection.
3. [flakes-concepts.md](flakes-concepts.md): design trade-offs and the legacy interfaces you may encounter.

Keep early flake wrappers thin. Package recipes remain ordinary functions; flake-parts is useful once output organization warrants another abstraction.

**Next:** [06 · Nixpkgs](../06-nixpkgs/README.md): simplify explicit package arguments with `callPackage` and package software with dependencies.

---
Sources:
- <https://nix.dev/concepts/flakes.html>
- <https://nix.dev/manual/nix/2.34/command-ref/new-cli/nix3-flake.html>
