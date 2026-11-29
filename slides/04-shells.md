---
marp: true
theme: nix-training
paginate: true
size: 16:9
title: "04 - Development Shells"
description: "Choosing Nix commands and defining a lightweight, repeatable development workspace"
---

<!-- _class: title -->
<!-- Source: ../04-shells/README.md#04--development-shells -->

# 04 - Development Shells

## Repeatable tools for a writable workspace

<!-- Presenter note: A development shell supports work; it is not the final artifact. -->

---

<!-- _class: section -->
<!-- Source: ../04-shells/README.md#04--development-shells -->

# Artifact vs workspace

| Derivation build | Development shell |
|---|---|
| Produces an immutable store output | Provides tools and variables |
| Uses declared build inputs | Can see mutable project files |
| Normally runs in the build sandbox | Can access home, network, and host tools |
| Demonstrates package dependency closure | Does not prove build isolation |

The same renderer can write to `$out/index.html` in a build or `./index.html` in a shell.

<!-- Presenter note: The shell is intentionally convenient; do not describe it as sandboxed. -->

---

<!-- Source: ../04-shells/nix-shell-vs-nix-develop.md#nix-develop-nix-shell-and-the-legacy-interface -->

# Select the command by intent

| Intent | Command |
|---|---|
| Build the current package | `nix build` |
| Enter the current project workspace | `nix develop` |
| Enter Hello's build environment | `nix develop .#hello` |
| Add a temporary locked tool | `nix shell --inputs-from . nixpkgs#jq` |
| Run a packaged program | `nix run` |

`nix-shell` is the legacy `shell.nix` / `default.nix` interface.

<!-- Presenter note: Emphasize that nix develop .#hello does not install Hello as a tool. -->

---

<!-- Source: ../04-shells/plain-flake-shell/devshell.nix#L1-L9 -->

# A compiler-free project shell

```nix
{ pkgs }:

pkgs.mkShellNoCC {
  packages = [ pkgs.jq ];
  REPORT_TITLE = "Gambiconf training";
  shellHook = ''
    printf 'Try: bash report.sh, or jq -r -f render.jq site.json\n'
  '';
}
```

- `packages` adds tools.
- Extra string attributes become environment variables.
- `shellHook` runs when the shell starts.
- Use `mkShell` instead when the workspace needs a compiler.

<!-- Presenter note: jq is the only extra tool in this core shell. -->

---

<!-- _class: demo -->
<!-- Source: ../04-shells/plain-flake-shell/README.md#json-tools-with-nix-develop--10-minutes -->

# Demo: interactive and noninteractive

From `04-shells/plain-flake-shell/`:

```sh
nix develop
printf '%s\n' "$REPORT_TITLE"
bash report.sh
exit
```

Run one command without opening an interactive shell:

```sh
nix develop --command bash report.sh
nix develop --command bash -c \
  'jq -r -f render.jq site.json > index.html'
```

<!-- Presenter note: The generated index.html remains in the writable working directory. -->

---

<!-- _class: exercise -->
<!-- Source: ../04-shells/plain-flake-shell/README.md#experiments -->

# Exercise: expose host impurity

1. Exit the shell.
2. Inspect `command -v jq` and `REPORT_TITLE`.
3. Temporarily remove jq from `packages`.
4. Re-enter and try the report.
5. Restore jq.

A host-installed jq may make the command succeed.

```text
shell success != proof of complete package dependencies
```

The module 03 sandboxed build is the stronger dependency test.

<!-- Presenter note: Inherited host state is expected shell behavior, not a Nix failure. -->

---

<!-- _class: section -->
<!-- Source: ../04-shells/devenv-shell/README.md#the-same-workspace-with-devenv---optional-5-10-minutes -->

# The same workspace with devenv

| Plain `mkShellNoCC` | `devenv.nix` |
|---|---|
| `packages = [ pkgs.jq ];` | `packages = [ pkgs.jq ];` |
| `REPORT_TITLE = ...;` | `env.REPORT_TITLE = ...;` |
| `shellHook = ...;` | `enterShell = ...;` |
| shell commands | named `report` and `render` scripts |

The exercise uses `devenv.lib.mkShell` and requires `--no-pure-eval` to discover its working directory.

Devenv adds framework inputs, so this is a walkthrough unless prewarmed.

<!-- Presenter note: Compare capabilities and closure cost without implying one universal choice. -->

---

<!-- _class: recap -->
<!-- Source: ../WORKSHOP.md#215-225---development-environment -->

# Recap

- Build artifacts with `nix build`.
- Define repeatable project tools with `devShells` and `mkShellNoCC`.
- Use `nix develop --command` for noninteractive workspace commands.
- Use `nix develop .#hello` for a package's build environment.
- Expect interactive shells to see writable files and host state.
- Reach for devenv when named scripts and richer workspace features justify it.

```text
derivation -> immutable artifact
devShell   -> productive workspace
```

<!-- Presenter note: Ask learners to explain why a passing shell command is not a sandboxed build. -->
