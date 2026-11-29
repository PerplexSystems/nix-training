# Compose two flakes · 15–20 minutes

This directory contains a consumer flake and a bundled `site/` flake copied from module 03. Copy the **whole directory** to keep the example standalone. `path:./site` is resolved relative to the directory containing this `flake.nix`, and must stay inside the same source tree ([Nix manual 2.35, path inputs](https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-flake.html#path-fetcher)). Use the training guest's Nix 2.35; very old Nix releases rejected relative path inputs.

```sh
nix flake metadata
nix flake show
nix build
nix run
nix flake check -L
```

Expected: metadata shows `site/nixpkgs` following `nixpkgs`; the default package contains the page, the default app prints it, and the `page` check verifies its heading.

## Follow the graph

Open `flake.nix`. `site.packages.${system}.default` consumes another flake's output. `site.inputs.nixpkgs.follows` selects the parent's package collection. The local `site/flake.lock` still lets the producer work independently; the consumer's lock governs its dependency graph when it is used as an input.

The wrapper app contains an explicit store reference to the page. Changing its source rebuilds the dependent app and check.

## Make a check fail

Change the title in `site/site.json`, then run `nix flake check -L`. The content check fails. Update the expected heading in the consumer's check and run again. Restore both edits when finished.

## Practice an input update

Do this separately from the core offline workshop; it needs network access and may download a new package set:

```sh
cp flake.lock flake.lock.before-update
nix flake update nixpkgs
diff -u flake.lock.before-update flake.lock
mv flake.lock.before-update flake.lock
```

Inspect the revision, hash and date before restoring the supplied pin. `nix flake lock` fills missing entries; it does not request a general dependency upgrade.

## Systems and abstractions

Inspect the three keys under `packages`, `apps` and `checks`. `forAllSystems` is `lib.genAttrs` applied to a list of system strings. It does not cross-compile packages; each system needs a matching builder. Cross-system **evaluation** is enough to inspect most of these outputs.

Larger repositories can use flake-parts to organize these per-system outputs. The repository root is a real example; the teaching flakes stay small enough to read directly.

---
Sources:
- <https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-flake.html>
- <https://nix.dev/concepts/flakes.html>
