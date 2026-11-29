# Declarative development shells

Expose an environment as `devShells.<system>.<name>` in a flake. The [complete plain-shell example](plain-flake-shell/flake.nix) supplies the supported systems and locked nixpkgs; its environment is:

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

The flake imports this function with its per-system `pkgs` and assigns the result to `devShells.${system}.default`.

```sh
nix develop
nix develop --command bash report.sh
```

## Key concepts

- **`mkShellNoCC`:** a standard shell environment without a compiler. Prefer it for tools such as jq. Use `mkShell` when a compiler is needed.
- **`packages`:** adds tools through `nativeBuildInputs`.
- **Environment variables:** extra unreserved, string-coercible attributes become environment variables.
- **`shellHook`:** runs on shell entry, including `nix develop --command`; it is not a package build phase.
- **`inputsFrom`:** shares build dependencies from existing derivations. It does not install their resulting executables.
- **Lock:** `nix develop` uses the current flake's resolved inputs. It is not necessary to import `<nixpkgs>` or fetch a separate tarball inside the shell definition.
- **Isolation:** interactive commands can access your home directory, network and inherited tools. This is not the build sandbox.

For automatic activation, an optional `.envrc` containing `use flake` works with nix-direnv. Read it before running `direnv allow`.

The older `shell.nix` / `nix-shell` interface remains useful when working with projects that use it; see the [comparison](nix-shell-vs-nix-develop.md).

---
Sources:
- <https://nix.dev/guides/recipes/sharing-dependencies.html>
- <https://nixos.org/manual/nixpkgs/unstable/#sec-pkgs-mkShell>
