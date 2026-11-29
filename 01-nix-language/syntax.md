# Syntax & Language Constructs

> Literals, attribute sets, `let`, `inherit`, functions, conditionals, assertions, `with`, and comments, plus the rules for identifiers and keywords.

## Literals
- **Numbers:** `123`, `123.43`, `.27e13`. The minimum int `-9223372036854775808` can't be written as a literal, because it is parsed as `-(9223372036854775808)`, which overflows.
- **Paths:** they need at least one `/`. `builder.sh` means "attribute `sh` of variable `builder`", while `./builder.sh` is a path.
  - `~/foo` is relative to `$HOME`. It is **not allowed in pure evaluation**.
  - Paths can be interpolated: `./a.${foo}/b.${bar}` is a path, but `a.${foo}/b.${bar}` is a division.
  - Prefer string literals for absolute paths written into config files. This avoids copying them into the store by accident.
- **Lookup paths:** `<nixpkgs>` also produce path values (see [scope.md](scope.md)).

## Lists
- Elements are separated by whitespace, so **function calls must be parenthesized**:
  `[ (f { x = y; }) ]` has one element, while `[ f { x = y; } ]` has two.
- Lists are lazy in their values but strict in their length. Access elements with `builtins.elemAt`.

## Attribute sets
```nix
{ x = 123; text = "Hello"; y = f { bla = 456; }; }
{ a.b.c = 1; a.b.d = 2; }            # attribute paths → nested sets
{ "$!@#?" = 123; }."$!@#?"           # any string can be a name
let n = "foo"; in { ${n} = 1; }.${n} # interpolated names
{ ${if cond then "bar" else null} = true; }  # null name → attribute omitted
{ a = "Foo"; }.c.d.e or "Xyzzy"      # `or` gives a default for a missing path
```
- **`__functor`:** a set with `__functor = self: arg: ...` can be called like a function. The set itself is passed in as `self`.
- **`rec { ... }`:** attributes can refer to each other. Watch out for `infinite recursion encountered`.

## `let` and `inherit`
```nix
let x = "foo"; y = "bar"; in x + y        # "foobar"

let x = 123; in { inherit x; y = 456; }   # { x = 123; y = 456; }
inherit (src-set) a b;                    # a = src-set.a; b = src-set.b;
let inherit (builtins) attrNames; in attrNames { a = 1; }
```
The old `let { ...; body = ...; }` form is deprecated.

## Functions
```nix
x: !x                                  # single identifier: matches anything
x: y: x + y                            # currying → partial application
{ x, y, z }: x + y + z                 # exactly these attributes
{ x, y ? "foo", ... }: x + y           # defaults + allow extra attributes
args@{ x, ... }: x + args.extra        # bind the whole argument too
{ x, y ? [ x ] }: y                    # defaults can reference other params
```
- Functions are anonymous. Name them by binding them in a `let` or an attribute set.
- ⚠️ `args@` does **not** include defaults: `(args@{ a ? 23, ... }: args) {}` returns `{}`.

## Control flow
```nix
if e1 then e2 else e3                  # e1 must be a bool
assert e1; e2                          # abort with a trace if e1 is false
assert sslSupport -> openssl != null;  # `->` is implication, the usual assert idiom
with pkgs; [ git curl ]                # bring set attributes into scope
```
- A `with` binding never shadows a `let`, `rec`, or function binding. Among nested `with`s, the innermost one wins.

## Comments
`# line comment` and `/* block comment */`. Block comments **cannot be nested**.

## Identifiers, names, and keywords
- **Identifier:** `[A-Za-z_][A-Za-z0-9_'-]*`. Hyphens and apostrophes are allowed, as in `foo-bar` and `x'`.
- **Name:** an identifier *or* a string literal. `{ foo = 1; }` and `{ "foo" = 1; }` are the same.
- **Reserved:** `assert else if in inherit let or rec then with`. `or` is sometimes accepted as a name for backwards compatibility, but don't rely on it.

## See also
- [operators.md](operators.md): precedence and semantics
- [scope.md](scope.md): how `let`, `rec`, functions, and `with` build scopes

---
Sources:
- <https://nix.dev/manual/nix/2.35/language/syntax.html>
- <https://nix.dev/manual/nix/2.35/language/identifiers.html>
