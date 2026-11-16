# The Module System

> NixOS configs, Home Manager, and many flake frameworks share one engine, `lib.evalModules`. Modules **declare** typed options and **define** values. The system merges every module's definitions according to each option's type, and exposes the lazily evaluated result as `config`.

## Anatomy of a module
```nix
{ lib, config, pkgs, ... }:        # args supplied by the module system
{
  imports = [ ./marker.nix ];       # pull in more modules

  options = {                       # DECLARE
    scripts.output = lib.mkOption {
      type = lib.types.lines;       # strings, merged with "\n"
    };
    map.zoom = lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      default = 10;
    };
    requestParams = lib.mkOption { type = lib.types.listOf lib.types.str; };
  };

  config = {                        # DEFINE (may set options declared elsewhere)
    requestParams = [
      "size=640x640"
      (lib.mkIf (config.map.zoom != null) "zoom=${toString config.map.zoom}")
    ];
  };
}
```
If a module has no `options`, you can drop the `config = { … }` wrapper and write the definitions at the top level. NixOS's `configuration.nix` does exactly this.

## Evaluating

Inspect the evaluated real modules from the web-lab directory:

```sh
host="web-lab-$(uname -m)"
nix eval ".#nixosConfigurations.$host.config.services.nginx.enable"
nix eval --raw ".#nixosConfigurations.$host.options.services.nginx.enable.type.description"
```

The first reads a merged value; the second reads the declared type. For a standalone module experiment, use `nixpkgs.lib.evalModules { modules = [ ./example.nix ]; }` inside a flake's outputs function, with `lib` from the locked nixpkgs input.

## Key ideas
- **Type checking:** a bad definition fails with a precise error, e.g. `A definition for option 'scripts.output' is not of type 'strings concatenated with "\n"'`.
- **Merging:** any module can define any option. How several definitions combine depends on the type: lists concatenate, `lines` join, attribute sets merge, and conflicting scalars are an error.
- **The `config` *argument* is not the `config` *attribute*.** The argument is the final, merged result of *all* modules, which is possible thanks to laziness. The attribute is *this* module's contributions.
- **`lib.mkIf cond value`** adds a definition only when `cond` holds. Use it instead of `if … then … else`, which can cause infinite recursion when it depends on `config`.
- **`default`** applies when nobody defines the option. `lib.mkDefault` and `lib.mkForce` adjust priority.
- **`imports`** splits configuration across files. Declarations and definitions can live in different files.

## Useful types (`lib.types.*`)
| Type | Accepts |
|---|---|
| `str`, `int`, `bool`, `path`, `package` | the basics |
| `lines` | strings joined with newlines |
| `listOf t`, `attrsOf t` | collections (merged) |
| `nullOr t` | `t` or `null` |
| `either a b`, `enum [ … ]` | unions / fixed choices |
| `strMatching "regex"` | a validated string, e.g. `"[A-Z0-9]"` |
| `ints.between 1 20` | a bounded int |
| `submodule { options = …; }` | nested structured values; a submodule can also be a function taking `{ name, … }` |

```nix
markerType = lib.types.submodule {
  options.location = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; };
  options.style.color = lib.mkOption {
    type = lib.types.either (lib.types.strMatching "0x[0-9A-F]{6}")
                            (lib.types.enum [ "red" "blue" "green" ]);
    default = "red";
  };
};
options.map.markers = lib.mkOption { type = lib.types.listOf markerType; };
options.users = lib.mkOption { type = lib.types.attrsOf (lib.types.submodule { … }); };
```

## See also
- [configuration.md](configuration.md): NixOS is just a very large set of modules
- [../01-nix-language/syntax.md](../01-nix-language/syntax.md): laziness and set patterns

---
Source: <https://nix.dev/tutorials/module-system/deep-dive.html>
