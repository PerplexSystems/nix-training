---
marp: true
theme: nix-training
paginate: true
size: 16:9
title: "02 - The Nix Store"
description: "A 15-minute lab on store paths, closures, and garbage-collection roots"
---

<!-- _class: title -->
<!-- Source: ../02-nix-store/README.md#02--the-nix-store -->

# 02 - The Nix Store

## Follow an artifact and its dependencies

Store path -> references -> closure -> roots

---

<!-- _class: demo -->
<!-- Source: ../02-nix-store/README.md#15-minute-core-lab -->

# Core lab: exact commands

From `00-getting-started/`:

```bash
nix build
readlink -f result
nix path-info --closure-size ./result
nix store ls ./result/bin
nix-store --query --references ./result
nix path-info --recursive ./result
nix-store --query --roots "$(readlink -f result)"
```

Do not run garbage collection in the workshop image.

<!-- Pause after each query and name what changed in the view. -->

---

<!-- Source: ../02-nix-store/store-paths.md#anatomy -->

# Store path anatomy

```text
/nix/store/<digest>-<name>
|--------| |------| |----|
store dir  opaque   readable
           identity label
```

- A store path identifies exactly one store object.
- The digest is 20 bytes, rendered as 32 Nix32 characters.
- Its computation depends on the path kind; treat it as opaque.
- The store directory is part of the digest.
- Store paths are obtained by adding or building objects, not inventing them.

---

<!-- Source: ../02-nix-store/store-objects.md#key-concepts -->

# References form a closure graph

```text
result
  |---> runtime library
  |       `---> loader
  `---> data file
```

- A reference is one direct edge to another store object.
- The runtime closure is the output plus all transitive references.
- A store holds an object only when it also holds every referenced object.
- `--references` shows direct edges; `--recursive` follows the closure.

<!-- Ask learners to point to one edge and then the whole reachable graph. -->

---

<!-- Source: ../02-nix-store/README.md#15-minute-core-lab -->
<!-- Source: ../FACILITATOR.md#teaching-thread -->

# Runtime is not build time

```text
compiler + source + build tools
              |
              v
        realised output
              |
              v
   runtime references and closure
```

- A compiler can be required to build GNU Hello.
- The installed executable need not reference that compiler.
- The runtime closure is deployable data, not the full build toolchain.
- Module 03 inspects the build environment separately.

---

<!-- Source: ../02-nix-store/profiles-and-gc.md#profiles--user-environments -->
<!-- Source: ../02-nix-store/profiles-and-gc.md#garbage-collection -->

# Profiles, roots, and reachability

```text
profile -> generation -> user environment -> packages
result  -------------------------------> output
```

- A profile is a symlink chain into immutable store objects.
- Switching its selected generation is atomic.
- A GC root keeps every reachable object alive.
- Old generations can keep old packages alive.
- Uninstalling or upgrading does not immediately delete store objects.

---

<!-- _class: exercise -->
<!-- Source: ../02-nix-store/README.md#15-minute-core-lab -->

# Name each observation

1. `result` is a convenient symlink; `readlink -f` finds the output.
2. `nix store ls` inspects files inside that output.
3. `--references` reports direct dependencies.
4. `--recursive` reports the complete runtime closure.
5. `--closure-size` estimates required storage or transfer.
6. `--roots` identifies what keeps the output alive.

Checkpoint: point to one output, one direct reference, its closure, and its root.

---

<!-- _class: recap -->
<!-- Source: ../02-nix-store/README.md#mental-model -->
<!-- Source: ../02-nix-store/README.md#15-minute-core-lab -->

# Recap: artifact to reachability

```text
file system object + references -> store object -> store path
                               -> closure
root -> reachable objects stay alive
```

- Store objects are immutable file-system data plus references.
- Direct references and transitive closures answer different questions.
- Runtime dependencies can be smaller than build dependencies.
- Profiles and result links are roots into the graph.
- A substituter serves existing objects; a remote builder executes work.
