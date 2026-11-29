# Strings: Interpolation & Context

> `${ … }` splices values into strings, paths, and attribute names. Every string also carries a hidden **context** that records which store paths it refers to.

## Interpolation
Interpolation works in strings, paths, and attribute names:

```nix
"--with-freetype2-library=${freetype}/lib"   # same as "…=" + freetype + "/lib"
./${foo}-${bar}.nix                          # path interpolation
let n = "foo"; in { ${n} = 123; }.${n}       # attribute names
```

What an interpolated expression is allowed to evaluate to:

| Value | Result |
|---|---|
| string | itself |
| path | **copied to the store**. You get the store path: `"${./foo}"` → `"/nix/store/…-foo"` |
| derivation | the store path of its first output: `"${pkgs.hello}"` -> `"/nix/store/<hash>-hello-<version>"` |
| set with `__toString` | `__toString self` (this takes precedence) |
| set with `outPath` | the value of `outPath` (this is how derivations and flake inputs work) |
| anything else | `error: cannot coerce a set to a string` |

### Escaping
```nix
"echo \${PATH}"          # regular string: backslash
''
  echo ''${PATH}
''                       # indented string: two single quotes
''$${BASHVAR}''          # `$${` is always literal (handy in Makefiles)
```
Indented strings (`'' … ''`) strip the common leading whitespace, which makes them ideal for scripts and config files.

## String context (advanced)
A string is really **(characters, context)**. The context is a set of store references that got attached through interpolation or concatenation. This lets Nix know, *without you tracking it*, which store paths must exist when that string is used, for example in a builder script.

Kinds of context element:
- **Constant:** a plain store path, as from `builtins.storePath "/nix/store/…-hello"` → `{ path = true; }`.
- **Output:** a specific output of a derivation → `{ outputs = [ "out" ]; }`.
- **Derivation deep:** a `.drv` together with its whole build closure → `{ allOutputs = true; }`. This is used with `exportReferencesGraph`.

Tools you'll rarely need:
- `builtins.hasContext s` and `builtins.getContext s` inspect the context.
- `builtins.unsafeDiscardStringContext s` drops it. "Unsafe" because the dependency tracking is lost.
- `builtins.appendContext s ctx` adds context.

Idiomatic Nix never touches context directly. It matters when you wonder *why* a string drags a dependency into a derivation.

## See also
- [types.md](types.md): string vs path
- [../03-derivations/derivations.md](../03-derivations/derivations.md): how context becomes build inputs

---
Sources:
- <https://nix.dev/manual/nix/2.34/language/string-interpolation.html>
- <https://nix.dev/manual/nix/2.34/language/string-context.html>
