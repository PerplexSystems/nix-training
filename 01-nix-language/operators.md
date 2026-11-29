# Operators

> From tightest to loosest binding: selection, application, negation, `?`, `++`, arithmetic, `!`, `//`, comparison, equality, `&&`, `||`, `->`, and the pipes.

## Precedence table

| Prec | Operator | Syntax | Assoc |
|---|---|---|---|
| 1 | Attribute selection | `set.a.b or default` | none |
| 2 | Function application | `f x` | left |
| 3 | Arithmetic negation | `-n` | none |
| 4 | Has attribute | `set ? a.b` | none |
| 5 | List concatenation | `l1 ++ l2` | right |
| 6 | Multiply / divide | `*` `/` | left |
| 7 | Add / subtract / concat | `+` `-` | left |
| 8 | Logical NOT | `!b` | none |
| 9 | Update | `s1 // s2` | right |
| 10 | Comparison | `<` `<=` `>` `>=` | none |
| 11 | Equality | `==` `!=` | none |
| 12 | AND | `&&` | left |
| 13 | OR | `\|\|` | left |
| 14 | Implication | `->` | right |
| 15 | Pipes (experimental) | `x \|> f`, `f <\| x` | left / right |

## Semantics worth remembering
- **Arithmetic:** int op int gives an int. If a float is involved, you get a float. Division by zero and integer overflow are evaluation errors.
- **`+` is overloaded:**
  - string + string → string (the contexts are merged)
  - path + path → path
  - path + string → path (the string must not have store context)
  - string + path → **string**, and the path is **copied to the store**
- **`//`** is a shallow, right-biased merge. It is strict in both sets but not in their values.
  `{ a = 1; b = 2; } // { b = 3; }` → `{ a = 1; b = 3; }`
- **`?`** tests for an attribute path: `{ a.b = 1; } ? a.b` → `true`.
- **Comparison:** numbers compare arithmetically, strings and paths lexicographically, lists item by item. Everything is implemented via `<`.
- **Equality:** sets compare by names, then values. Lists compare by length, then items. Distinct functions are never equal, *but* identical functions inside a list or set may compare equal (value identity optimization). `let x = { x = x; }; in x == x` is `true`.
- **Short-circuit:** `&&`, `||`, and `->` only evaluate their right side when needed:
  `false && throw "x"` → `false`; `false -> throw "x"` → `true`.
- `A || B && C || D && E` parses as `A || (B && C) || (D && E)` (disjunctive normal form).

## Pipe operators (experimental)
```nix
1 |> builtins.add 2 |> builtins.mul 3   # 9
builtins.add 1 <| builtins.mul 2 <| 3   # 7
```
Enable them with `extra-experimental-features = pipe-operators`.

## See also
- [syntax.md](syntax.md): `or` defaults in attribute selection
- [strings.md](strings.md): what gets copied to the store

---
Source: <https://nix.dev/manual/nix/2.35/language/operators.html>
