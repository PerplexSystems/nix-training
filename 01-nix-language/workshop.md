# Read Nix Package Recipes - 30 Minutes

The goal is to read the package expressions used later in the workshop. Nix is
a small expression language; most apparent complexity comes from the packaging
and module libraries built with it.

Run the examples in `nix repl`. Use `:p` before an expression when laziness
hides nested values, and `:q` to exit.

## 0-5 Minutes: Values and Attribute Sets

> An attribute set is a collection of name-value-pairs, where names must be unique.
>
> — [nix.dev, Nix language basics](https://nix.dev/tutorials/nix-language#attribute-set)

Nix data is close to JSON, but lists use spaces and assignments end in
semicolons.

```nix
{
  name = "training-site";
  enabled = true;
  topics = [ "language" "store" "packages" ];
  server.port = 8080;
}
```

Try:

```nix
({ server.port = 8080; }).server.port
({ port = 8080; }).port or 80
({ port = 8080; }) ? port
```

An attribute set groups named values. A list is ordered. Neither is mutated.

## 5-9 Minutes: Local Names

> `let` expressions allow assigning names to values for repeated use.
>
> — [nix.dev, Nix language basics](https://nix.dev/tutorials/nix-language#let-in)

`let` introduces names for one expression. Definitions are not sequential.

```nix
let
  greeting = "Hello";
  audience = "Gambiconf";
in
{
  message = "${greeting}, ${audience}!";
  length = builtins.stringLength greeting;
}
```

`inherit` avoids repeating `name = name`:

```nix
let name = "training-site"; version = "1";
in { inherit name version; }
```

## 9-17 Minutes: Functions

> A function always takes exactly one argument. Argument and function body are separated by a colon (`:`).
>
> — [nix.dev, Nix language basics](https://nix.dev/tutorials/nix-language#functions)

Function application uses whitespace: `f x` calls `f` with `x`.

```nix
(x: x + 1) 2
(name: "Hello, ${name}!") "Gambiconf"
```

Packages normally take an attribute set so dependencies are named:

```nix
let
  makeMessage = { greeting, audience ? "world" }:
    "${greeting}, ${audience}!";
in
makeMessage { greeting = "Hello"; audience = "Nix"; }
```

Read the punctuation aloud:

- `{ greeting, audience ? "world" }:` declares a function.
- `{ greeting = "Hello"; audience = "Nix"; }` is its argument.
- `makeMessage { ... }` applies the function.

This is the shape used by `callPackage`: dependency names in a package
function are matched with names in the nixpkgs package set.

## 17-21 Minutes: Strings, Shell, and Paths

Indented strings are convenient for builder shell code:

```nix
let output = "index.html";
in ''
  mkdir -p "$out"
  printf '%s\n' "ready" > "$out/${output}"
''
```

`${output}` is Nix interpolation. `$out` is left for the builder's shell. A
path such as `./site.json` is a Nix path value, not the string
`"./site.json"`. Using a path as a derivation input makes its contents part of
the build description.

## 21-24 Minutes: Laziness

> The Nix language uses lazy evaluation, and `nix repl` by default only computes values when needed.
>
> — [nix.dev, Nix language basics](https://nix.dev/tutorials/nix-language#interactive-evaluation)

Nix evaluates values when they are demanded:

```nix
({ used = 1; broken = builtins.throw "not demanded"; }).used
```

This permits large package sets and recursive composition without evaluating
or building every package. Laziness does not mean a derivation builds during
ordinary language evaluation.

## 24-26 Minutes: Builtins and nixpkgs Libraries

> Nix comes with many functions that are built into the language. They are implemented in C++ as part of the Nix language interpreter.
>
> — [nix.dev, Nix language basics](https://nix.dev/tutorials/nix-language#builtins)

`builtins` is part of the Nix evaluator. `lib` and build helpers come from
nixpkgs.

```nix
builtins.map (x: x * 2) [ 1 2 3 ]
builtins.attrNames { jq = 1; nginx = 2; }
```

Later expressions use `pkgs.runCommand`, `pkgs.callPackage`, and
`pkgs.lib.genAttrs`. These are library functions, not language syntax.

## 26-30 Minutes: Read a Real Recipe

Open `../03-derivations/01-gnu-hello/hello.nix` and identify:

1. The outer function and its two named dependencies.
2. The call to `stdenv.mkDerivation`.
3. The attribute set passed to that function.
4. The fetcher call and its attribute-set argument.
5. Boolean, string, and interpolated-string values.

Then open that exercise's `flake.nix`. Do not unpack every output yet. Find
where nixpkgs is pinned, where a package set is selected for `system`, and where
the Hello function receives its dependencies.

Checkpoint: explain why `hello.nix` is a function that returns a derivation,
rather than a derivation that somehow imports its own dependencies.

## Reference Material

The full language notes cover features intentionally omitted from the timed
path:

- [Types](types.md)
- [Syntax](syntax.md)
- [Operators](operators.md)
- [Scope](scope.md)
- [Strings and context](strings.md)
- [Builtins](builtins.md)

---
Sources:
- <https://nix.dev/tutorials/nix-language>
- <https://nix.dev/manual/nix/2.35/language/index.html>
