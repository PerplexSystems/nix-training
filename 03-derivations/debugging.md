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
- `nix build --keep-failed` keeps the build dir for inspection. Adding `breakpointHook` to `nativeBuildInputs` pauses a failing build so you can attach with `cntr`.

## See also
- [import-from-derivation.md](import-from-derivation.md)
- [../05-flakes/](../05-flakes/README.md): flake refs used by `:lf`

---
Source: <https://nixos-and-flakes.thiscute.world/best-practices/debugging>
