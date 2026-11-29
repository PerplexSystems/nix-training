---
marp: true
theme: nix-training
paginate: true
size: 16:9
title: "01 - The Nix Language"
description: "A 30-minute guided lab for reading Nix package recipes"
---

<!-- _class: title -->
<!-- Source: ../01-nix-language/workshop.md#read-nix-package-recipes---30-minutes -->

# 01 - The Nix Language

## Read package recipes in 30 minutes

Values -> functions -> GNU Hello

<!-- Keep the goal narrow: make module 03 recipes readable. -->

---

<!-- _class: section -->
<!-- Source: ../01-nix-language/workshop.md#read-nix-package-recipes---30-minutes -->
<!-- Source: ../WORKSHOP.md#010-040---read-the-nix-language -->

# The timed path

| Time | Focus |
|---|---|
| 0-5 | Values and attribute sets |
| 5-9 | Local names |
| 9-17 | Functions |
| 17-21 | Strings, shell, and paths |
| 21-24 | Laziness |
| 24-26 | Builtins and nixpkgs libraries |
| 26-30 | Read GNU Hello |

Run examples in `nix repl`. Use `:p` to force nested values and `:q` to exit.

---

<!-- _class: demo -->
<!-- Source: ../01-nix-language/workshop.md#0-5-minutes-values-and-attribute-sets -->

# 0-5: Values and attribute sets

```nix
{
  name = "training-site";
  enabled = true;
  topics = [ "language" "store" "packages" ];
  server.port = 8080;
}
```

```nix
({ server.port = 8080; }).server.port
({ port = 8080; }).port or 80
({ port = 8080; }) ? port
```

An attribute set groups named values. A list is ordered. Neither is mutated.

---

<!-- _class: demo -->
<!-- Source: ../01-nix-language/workshop.md#5-9-minutes-local-names -->

# 5-9: Local names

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

---

<!-- _class: demo -->
<!-- Source: ../01-nix-language/workshop.md#9-17-minutes-functions -->

# 9-17: Functions

Every function takes one argument. Application uses whitespace.

```nix
(x: x + 1) 2
(name: "Hello, ${name}!") "Gambiconf"
```

Packages usually take an attribute set so dependencies have names:

```nix
let
  makeMessage = { greeting, audience ? "world" }:
    "${greeting}, ${audience}!";
in
makeMessage { greeting = "Hello"; audience = "Nix"; }
```

---

<!-- _class: demo -->
<!-- Source: ../01-nix-language/workshop.md#17-21-minutes-strings-shell-and-paths -->

# 17-21: Strings, shell, and paths

```nix
let output = "index.html";
in ''
  mkdir -p "$out"
  printf '%s\n' "ready" > "$out/${output}"
''
```

- `${output}` is Nix interpolation.
- `$out` is left for the builder's shell.
- `./site.json` is a path value, not the string `"./site.json"`.
- A path used as a derivation input becomes part of the build description.

---

<!-- _class: demo -->
<!-- Source: ../01-nix-language/workshop.md#21-24-minutes-laziness -->

# 21-24: Laziness

Nix evaluates values when they are demanded:

```nix
({
  used = 1;
  broken = builtins.throw "not demanded";
}).used
```

- The result is `1`.
- Large package sets need not evaluate every package.
- Evaluation does not build a derivation.

<!-- Contrast forcing a value with realising a build output. -->

---

<!-- _class: demo -->
<!-- Source: ../01-nix-language/workshop.md#24-26-minutes-builtins-and-nixpkgs-libraries -->

# 24-26: Builtins versus libraries

`builtins` is part of the Nix evaluator:

```nix
builtins.map (x: x * 2) [ 1 2 3 ]
builtins.attrNames { jq = 1; nginx = 2; }
```

These come from nixpkgs, not the language:

```nix
pkgs.runCommand
pkgs.callPackage
pkgs.lib.genAttrs
```

---

<!-- _class: exercise -->
<!-- Source: ../01-nix-language/workshop.md#26-30-minutes-read-a-real-recipe -->
<!-- Source: ../03-derivations/01-gnu-hello/hello.nix -->

# 26-30: Read GNU Hello

Open `../03-derivations/01-gnu-hello/hello.nix` and find:

1. The outer function and its two dependencies.
2. The call to `stdenv.mkDerivation`.
3. The attribute set passed to it.
4. The `fetchurl` call and its argument.
5. Boolean, string, and interpolated-string values.

```nix
src = fetchurl {
  url = "https://ftp.gnu.org/gnu/hello/hello-${version}.tar.gz";
  sha256 = "1ayhp9v4m4rdhjmnl2bq3cibrbqqkgjbl3s7yk2nhlh8vj3ay16g";
};
```

---

<!-- _class: exercise -->
<!-- Source: ../01-nix-language/workshop.md#26-30-minutes-read-a-real-recipe -->
<!-- Source: ../03-derivations/01-gnu-hello/flake.nix -->

# Follow the dependencies

Open the exercise's `flake.nix` and locate:

```nix
inputs.nixpkgs.url =
  "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
```

```nix
pkgs = nixpkgs.legacyPackages.${system};
hello = import ./hello.nix {
  inherit (pkgs) stdenv fetchurl;
};
```

Checkpoint: why is `hello.nix` a function that returns a derivation?

---

<!-- _class: recap -->
<!-- Source: ../01-nix-language/workshop.md#26-30-minutes-read-a-real-recipe -->
<!-- Source: ../FACILITATOR.md#teaching-thread -->

# Recap: read the shape

```text
named dependencies
       |
       v
function -> mkDerivation call -> attribute-set argument
```

- Nix data resembles JSON, with functions and path values added.
- A package recipe is a function from dependencies to a derivation.
- Values are immutable and evaluated lazily.
- A derivation description is not a realised build output.

---

<!-- _class: section -->
<!-- Source: ../01-nix-language/workshop.md#reference-material -->
<!-- Source: ../01-nix-language/README.md#extended-reading-order -->

# Appendix: language reference

Not part of the timed path:

- `types.md`: ten value types and special path behavior
- `syntax.md`: control flow, assertions, `with`, and identifiers
- `operators.md`: precedence, shallow `//`, and experimental pipes
- `scope.md`: static scope and impure lookup paths
- `strings.md`: escaping and advanced string context
- `builtins.md`: categorized evaluator primitives

Use the module notes as canonical reference material.
