# 00 · Getting started with a flake

**Goal:** build and run a package before unpacking the language behind it. Allow
10 minutes in the core workshop; keep the Git note as post-workshop reference.

Use the [training VM](../README.md#training-vm), or an existing Nix installation with `nix-command` and `flakes` enabled. On another installation, add `experimental-features = nix-command flakes` to `~/.config/nix/nix.conf` (create the file if needed). The supplied VM already enables both.

## Words you'll see

> `flake.nix` is a file that declares inputs and outputs with a standard structure.
>
> — [nix.dev, Flakes](https://nix.dev/concepts/flakes.html)

- **flake**: a directory with a `flake.nix`. This directory is one.
- **input**: something the flake depends on. Here, the nixpkgs package collection.
- **output**: something the flake provides. Here, a package called `default`.
- **store path**: a read-only directory under `/nix/store` that holds a build result.

The [glossary](../GLOSSARY.md) has the official definitions. You don't need them yet: run the commands first.

## Run the example

From the repository root:

```sh
cd 00-getting-started
nix flake show
nix run
nix run -- --greeting="Hello, Gambiconf!"
nix build
./result/bin/hello
nix flake metadata
```

Expected: `nix flake show` lists a default package for each supported system; `nix run` prints `Hello, world!`; the next command prints your greeting. `nix build` creates a `result` symlink into `/nix/store`. Nix can download an existing output instead of compiling it.

Commands here run from this directory. The repository root has a separate flake for building training images and maintaining the course. Each exercise has its own flake and can be copied independently.

## Four things to recognize

| Part | Meaning |
|---|---|
| `inputs.nixpkgs` | Where the package collection comes from |
| `flake.lock` | The exact resolved dependency, including its revision and hash |
| `packages.<system>.default` | What `nix build` selects on your architecture |
| `result` | A symlink to the realised output, not the build recipe |

The URL names a moving channel, but the **supplied lock file pins its resolution**. Keep it; do not update it during the workshop. The exercises use the same nixpkgs source and revision to reuse downloads. A remote command such as `nix run nixpkgs#hello` does not automatically use this directory's lock.

`forAllSystems` repeats the package definition for x86_64 Linux, ARM64 Linux and Apple Silicon macOS. This nixpkgs pin no longer supports Intel macOS; use the x86_64 Linux training VM on an Intel Mac. Treat the loop as supplied scaffolding for now; [module 01](../01-nix-language/README.md) explains the language and [module 05](../05-flakes/README.md) explores the output structure.

## A small experiment

1. Run `nix build` again. Already available outputs are reused.
2. Change the argument to `--greeting`. This changes program execution, not the build inputs.
3. Inspect `result` with `readlink result`. Module 02 explains that path.

The default package here comes from nixpkgs. In module 03 you will write your own recipe and compile GNU Hello from source.

## Git and new files

Inside a Git repository, Nix normally sees tracked files, including their current edits. When adding a file, run `git add <file>` before referring to it from the flake. A commit is not required to try it. A dirty-tree warning is normal while experimenting.

**Next:** [01 · Nix language](../01-nix-language/README.md).

---
Sources:
- <https://nix.dev/concepts/flakes.html>
- <https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-flake.html>
