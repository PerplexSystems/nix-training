# `nix develop`, `nix shell`, and the legacy interface

| Command | Selects | Provides |
|---|---|---|
| `nix develop` | Current flake's default devShell, falling back to a default package | A development/build environment, including hooks |
| `nix develop .#hello` | Named devShell or package | The selected environment; for a package, its build dependencies |
| `nix shell --inputs-from . nixpkgs#jq` | A package from the current flake's nixpkgs input | Tools on `PATH`, without `shellHook` |
| `nix run` | Default app or runnable package | Executes a program |
| `nix-shell` | Legacy `shell.nix`, then `default.nix` | A development/build environment |

## Package build environments

From the [GNU Hello exercise](../03-derivations/01-gnu-hello/README.md):

```sh
nix develop .#hello
type -a cc make
exit
```

`hello` is a **package output**, so Nix provides its build environment. It does not simply add `hello` to your path. `nix develop` records a modified derivation's environment and makes its dependencies available; normal package compilation is not required to enter it.

To inspect the source interactively, from that same directory:

```sh
nix develop .#hello
work=$(mktemp -d)
cd "$work"
unpackPhase
cd "$sourceRoot"
configurePhase
buildPhase
exit
```

These commands use Hello's default phases. Custom phase attributes can contain shell strings rather than function names; inspect them before replaying another package's phases.

## Legacy reference

Older projects may use `nix-shell`, `shell.nix`, or `#! nix-shell` scripts. They are separate entry points, not prerequisites for flakes. `nix-shell --pure` reduces inherited environment variables but does not sandbox interactive commands. Likewise, `nix develop` does not isolate arbitrary shell commands from the host.

---
Sources:
- <https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-develop.html>
- <https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-env-shell.html>
- <https://nix.dev/manual/nix/2.35/command-ref/nix-shell.html>
