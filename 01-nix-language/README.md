# The Nix Language

The Nix language exists to create and compose **derivations**, which are precise descriptions of how to turn existing files into new ones. It is:

- **Domain-specific:** it has path primitives, indented strings and interpolation, and string contexts for linking files.
- **Declarative:** there are no sequential steps. Dependencies flow only through data.
- **Pure:** values never change, and the same inputs give the same outputs.
- **Functional:** functions are ordinary values.
- **Lazy:** values are computed only when they are needed.
- **Dynamically typed:** type errors show up at evaluation time.

## Three-hour workshop

Use the [30-minute guided language lab](workshop.md). It teaches the constructs
needed to read the package recipes in module 03. The files below are reference
material and are not required during the timed workshop.

## Extended reading order

**Prerequisite:** [00 · Getting started](../00-getting-started/README.md). Keep its `flake.nix` open: `inputs` is an attribute set, `outputs` is a function, and `forAllSystems` applies another function to each supported system. You can use the supplied scaffold while learning these pieces.

1. [types.md](types.md): the ten value types, and why paths are special
2. [syntax.md](syntax.md): literals, sets, `let`/`inherit`, functions, `if`/`assert`/`with`, and identifiers
3. [operators.md](operators.md): the precedence table, `//`, `?`, and `+` on paths and strings
4. [scope.md](scope.md): static scoping, why `with` never shadows, and `<nixpkgs>` lookup paths
5. [strings.md](strings.md): interpolation rules, escaping, and string context
6. [builtins.md](builtins.md): a categorized tour of `builtins.*`

## Cheat Sheet
```nix
"hello ${name}"              ''multi-line string''     # comment
true  null  123  3.141       /etc  ./foo.png  ~/.config  <nixpkgs>
{ x = 1; y.z = 2; }          rec { a = 1; b = a; }      [ 1 "two" ./three ]
s.x   s.x or 3   s ? x       s1 // s2                   l1 ++ l2
if c then a else b           assert c; e                let x = 1; in x
with pkgs; [ git ]           inherit x;  inherit (pkgs) lib stdenv;
x: x + 1     x: y: x + y     { a, b ? 2, ... }@args: a + b
import ./foo.nix             map (x: x * 2) [ 1 2 3 ]
```

Try expressions interactively with `nix repl`. From `00-getting-started/`, use `:lf .` to load the locked flake, then inspect `inputs.nixpkgs` and `outputs.packages`. Lookup paths such as `<nixpkgs>` are language reference material; the exercises resolve dependencies through flake inputs.

**Next:** [02 · The Nix Store](../02-nix-store/README.md). Once you know the language, see where its values end up.

---
Sources:
- <https://nix.dev/manual/nix/2.34/language/index.html>
- For a gentler tutorial, see <https://nix.dev/tutorials/nix-language>
