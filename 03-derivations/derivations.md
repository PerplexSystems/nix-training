# The `derivation` Primitive

> `derivation { … }` takes an attribute set that describes a build. As a side effect of evaluation, it writes a `.drv` file to the store and returns an attribute set with the output paths. Everything else (`mkDerivation`, `runCommand`, …) is built on top of it.

## Required attributes
| Attr | Type | Meaning |
|---|---|---|
| `name` | string | Gives `/nix/store/<hash>-<name>.drv` and output `/nix/store/<hash>-<name>[-<output>]` |
| `system` | string | Where it can be built: e.g. `"x86_64-linux"`; pass it from the flake's per-system definition |
| `builder` | path/string | An executable in the store, e.g. `"${pkgs.bash}/bin/bash"`; copying a script alone does not declare its interpreter |

## Optional attributes
- `args`: a list of strings passed to the builder. Default `[ ]`.
- `outputs`: default `[ "out" ]`. Each output name becomes an **env var holding its store path**. Split outputs let consumers depend on (and GC) only what they need:

```nix
derivation {
  name = "example";
  outputs = [ "lib" "dev" "doc" "out" ];   # first one = default output
  …
}
# → …-example-lib, …-example-dev, …-example-doc, …-example
# myPackage == myPackage.lib;  myPackage.dev selects another output
```
- **Every other attribute becomes an environment variable** for the builder:

| Nix value | Env var value |
|---|---|
| string | unchanged |
| int / float | decimal / scientific notation |
| path | **copied to the store**, and the store path is used |
| derivation | **built first**, and the path of its default output is used |
| list | elements joined with spaces |
| `true` / `false` / `null` | `"1"` / `""` / `""` |

This is how dependencies are wired up. Referring to another derivation (directly or via string context) makes it a build input.

## Minimal example
```nix
{ bash, system }:
builtins.derivation {
  name = "hello-txt";
  inherit system;
  builder = "${bash}/bin/bash";
  args = [ "-c" ''printf 'hello\n' > "$out"'' ];
}
```
```sh
cd 00-raw-derivation
nix derivation show         # inspect before realisation
nix build -L
cat result
```

The runnable [raw derivation flake](00-raw-derivation/README.md) supplies Bash and `system` explicitly. `builtins.currentSystem` is unavailable during pure flake evaluation; a host `/bin/sh` is not a portable sandboxed builder.

## Evaluation → instantiation → realisation
1. **Evaluate** the Nix expression → a derivation value.
2. **Instantiate** → the `.drv` file is written to the store (`nix derivation show` exposes its description).
3. **Realise** → the builder runs in a sandbox, or outputs are substituted (`nix build`).

## See also
- [advanced-attributes.md](advanced-attributes.md): output checks, fixed-output and CA derivations
- [../01-nix-language/strings.md](../01-nix-language/strings.md): string context carries the dependencies
- [../06-nixpkgs/stdenv.md](../06-nixpkgs/stdenv.md): `stdenv.mkDerivation`, the wrapper you'll really use

---
Source: <https://nix.dev/manual/nix/2.35/language/derivations.html>
