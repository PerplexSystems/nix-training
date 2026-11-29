# Debugging Nix Expressions & Derivations

> Start with more output (`--show-trace -L -v`). Then explore interactively in `nix repl`, where you can load a flake and tab-complete through its entire config.

## 1. Get detailed errors
```sh
sudo nixos-rebuild switch --flake .#myhost --show-trace --print-build-logs --verbose
sudo nixos-rebuild switch --flake .#myhost --show-trace -L -v   # short form
nix build .#pkg --show-trace -L
nix log /nix/store/…-pkg.drv          # the log of a past build
```

## 2. Explore with `nix repl`
```sh
nix repl
# At the prompt: :lf .
```
Start in an exercise directory. `:lf .` loads that exercise's locked inputs and outputs, without a channel or registry lookup.
Useful REPL commands:

| Cmd | Does |
|---|---|
| `:lf <ref>` | load a flake (`:lf .`) and add `inputs` and `outputs` to scope |
| `:l <path>` | load a Nix file |
| `:e <expr>` | open the package or function source in `$EDITOR` |
| `:p <expr>` | print recursively (deep evaluation) |
| `:t <expr>` | describe the type |
| `:b <expr>` / `:bl` | build (`:bl` also creates GC roots) |
| `:log <expr>` | show build logs |
| `:doc <builtin>` | show docs for a builtin |
| `:r` | reload files |
| `:te` | toggle error traces |
| `:sh` / `:u` | enter a shell with the build deps, or with the result |

Tab completion is the killer feature:
```
nix-repl> :lf .
nix-repl> outputs.nixosConfigurations.<TAB>
nix-repl> outputs.nixosConfigurations.myhost.config.services.<TAB>
nix-repl> outputs.nixosConfigurations.myhost.config.networking.hostName
"myhost"
```

## 3. More tools
The source page leaves these sections as TODO. They are filled in here from the Nix manual and nixpkgs:
- `builtins.trace "msg" value`, `lib.debug.traceVal`, and `lib.debug.traceSeq` print during evaluation (see [../01-nix-language/builtins.md](../01-nix-language/builtins.md)).
- `nix eval --debugger …` or `builtins.break` gives you an interactive debugger at the error or breakpoint.
- `NIX_DEBUG=7` (set as a derivation attribute) makes stdenv's setup scripts very verbose, printing every command.
- `nix build --keep-failed` keeps the build dir for inspection.
- `breakpointHook` (Linux only), as described in the Nixpkgs manual:

  > This hook makes a build pause instead of stopping when a failure occurs. It prevents Nix from cleaning up the build environment immediately and allows the user to attach to the build environment. Upon a build error, it will print instructions that can be used to enter the environment for debugging. The `breakpointHook` is only available on Linux. To use it, add `breakpointHook` to `nativeBuildInputs` in the package to be inspected.
  >
  > — [Nixpkgs manual, breakpointHook](https://nixos.org/manual/nixpkgs/unstable/#breakpointhook)

## See also
- [import-from-derivation.md](import-from-derivation.md)
- [../05-flakes/](../05-flakes/README.md): flake refs used by `:lf`

---
Sources:
- <https://nixos-and-flakes.thiscute.world/best-practices/debugging> (community guide; structure of this note)
- <https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-repl.html> (official `nix repl` reference)
- <https://nixos.org/manual/nixpkgs/unstable/#breakpointhook>
