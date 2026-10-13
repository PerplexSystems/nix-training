# `callPackage`: Parameterised Package Recipes

> Every nixpkgs package is a **function of its dependencies**. `callPackage` calls that function, filling in each argument from `pkgs` automatically, and makes the result overridable.

## Automatic arguments
```nix
# hello.nix: a recipe is a function
{ writeShellScriptBin, audience ? "world" }:
writeShellScriptBin "hello" ''
  echo "Hello, ${audience}!"
''
```
```nix
# Inside a flake's per-system package definition, with pkgs from its nixpkgs input:
rec {
  hello       = pkgs.callPackage ./hello.nix { audience = "people"; };  # explicit args win
  hello-folks = hello.override { audience = "folks"; };                  # re-call with new args
}
```
```sh
nix run .#hello-folks   # Hello, folks!
```
- For each function argument, `callPackage` passes `pkgs.<name>` if it exists. The second argument supplies or overrides specific values.
- Real-world use: `callPackage ./go-program.nix { buildGoModule = buildGo121Module; }` swaps the toolchain.
- `.override` changes the **function arguments**, whether they were filled in automatically or passed explicitly (see [overrides-and-overlays.md](overrides-and-overlays.md)).

## Your own package set with `callPackageWith`
When packages depend on each other, don't thread them through by hand:
```nix
let
  pkgs = nixpkgs.legacyPackages.${system};
  callPackage = pkgs.lib.callPackageWith (pkgs // packages);
  packages = {
    a = callPackage ./a.nix { };
    b = callPackage ./b.nix { };   # gets `a` automatically
    c = callPackage ./c.nix { };   # gets `b` automatically
  };
in packages
```
This works only because Nix is **lazy**: `packages` is referenced while it is still being defined. Names in `packages` take precedence over `pkgs`.

## Why follow the convention
- Parameterised builds, where one recipe gives many variants
- Overridable builds for free
- Concise, self-wiring package sets
- Your code reads like nixpkgs, so other Nix users can follow it

## See also
- [packaging.md](packaging.md): writing the recipe itself
- [../01-nix-language/syntax.md](../01-nix-language/syntax.md): set patterns and defaults

---
Source: <https://nix.dev/tutorials/callpackage.html>
