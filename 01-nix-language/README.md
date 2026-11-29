# The Nix Language

> The Nix language is designed for conveniently creating and composing derivations – precise descriptions of how contents of existing files are used to derive new files. It is a domain-specific, purely functional, lazily evaluated, dynamically typed programming language.
>
> — [nix.dev, Nix language basics](https://nix.dev/tutorials/nix-language)

If you know JSON, you already know half of it. nix.dev puts it this way:

> If you are familiar with JSON, imagine the Nix language as JSON with functions.

What each of those words means in practice:

- **Domain-specific:** built for describing files and builds. It has path values (`./site.json`), multi-line strings, and `${ }` interpolation.
- **Purely functional:** values never change once created, and functions have no side effects.
- **Lazily evaluated:** a value is computed only when something needs it.
- **Dynamically typed:** type mistakes show up when you evaluate the code, not before.

A *derivation* is a build recipe; see the [glossary](../GLOSSARY.md).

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
- <https://nix.dev/manual/nix/2.35/language/index.html>
- For a gentler tutorial, see <https://nix.dev/tutorials/nix-language>
