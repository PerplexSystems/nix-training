# Data Types

> Every Nix value has one of ten types: seven primitives or compounds you use daily, plus functions and the rare "external" type.

## Key concepts

| Type | Notes | Predicate |
|---|---|---|
| Integer | Signed 64-bit. Negative literals are really unary negation applied to a positive literal. | `builtins.isInt` |
| Float | 64-bit IEEE 754. | `builtins.isFloat` |
| Boolean | `true` / `false` (also `builtins.true`, `builtins.false`). | `builtins.isBool` |
| String | An immutable byte sequence plus a **string context** (see [strings.md](strings.md)). Nix has no notion of character encoding. | `builtins.isString` |
| Path | A canonical POSIX path. It is a distinct type from string, even when the bytes are the same. | `builtins.isPath` |
| Null | The single value `null`. | `builtins.isNull` |
| Attribute set | `{ name = value; ... }` | `builtins.isAttrs` |
| List | `[ a b c ]` | `builtins.isList` |
| Function | `arg: body` | `builtins.isFunction` |
| External | An opaque value created by a Nix plugin. | — |

### Paths deserve special attention
- Path values are normalized, like `realpath` but without resolving symlinks. They never contain trailing or duplicate slashes, `.`, or `..`.
- Relative path literals resolve against the directory of the file that contains them.
- A path doesn't have to exist to be a valid value. However, **turning a path into a string copies it into the store**:
  `"${./foo.txt}"` → `"/nix/store/<hash>-foo.txt"`.
- Prefer paths over strings for local files. Tooling understands them (completion, jump-to-file), and so does the store.

## Examples

```nix
builtins.typeOf 1          # "int"
builtins.typeOf 1.0        # "float"
builtins.typeOf ./.        # "path"
builtins.typeOf "./."      # "string"
builtins.typeOf (x: x)     # "lambda"
```

## Gotchas
- Nix assumes input files don't change during an evaluation. In `nix repl`, if you edit a file and re-interpolate its path, you may get the old store path back. Use `:r` to reload.

## See also
- [syntax.md](syntax.md): how to write literals for each type
- [strings.md](strings.md): string context and interpolation
- [../02-nix-store/store-paths.md](../02-nix-store/store-paths.md): what a path becomes once it is copied to the store

---
Source: <https://nix.dev/manual/nix/2.34/language/types.html>
