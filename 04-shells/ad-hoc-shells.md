# Ad hoc tools with `nix shell`

For a temporary tool, use `nix shell`. It adds executables to `PATH`; it does not run a development shell's activation hook or provide a package's complete build environment.

From an exercise flake with a locked nixpkgs input:

```sh
nix shell --inputs-from . nixpkgs#jq --command jq --version
```

`--inputs-from .` makes the indirect `nixpkgs` reference use this flake's input. In contrast:

```sh
nix shell nixpkgs#jq
```

uses the registry's nixpkgs resolution, which need not match the exercise lock and may download a different package set.

For a repeatable project environment, put its tools in `devShells` and use `nix develop`. For a one-off executable, `nix run` can build and launch it without opening a shell.

## Legacy equivalent

You may encounter `nix-shell -p jq` in older documentation. It uses the lookup-path package set rather than this exercise's flake inputs. We use the flake CLI for the course's main workflow.

---
Sources:
- <https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-env-shell.html>
- <https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-flake.html>
