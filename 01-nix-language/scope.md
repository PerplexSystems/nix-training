# Scope & Lookup Paths

> Nix is statically scoped. `let`, `rec`, and function arguments add *explicit* bindings, and `with` adds *implicit* ones. `<name>` lookup paths resolve through `NIX_PATH`.

## Scoping rules
- A scope is a dictionary: name → (expression, definition type). The definition type is **explicit** or **implicit**.
- **Explicit** definitions come from `let … in`, `rec { … }`, and function parameters.
- **Implicit** definitions come only from `with e; …`.
- The outermost scope is the built-in global scope, which contains things like `map`, `import`, `builtins`, and `true`.
- Explicit definitions can replace any definition. **Implicit definitions can only replace other implicit ones.** That's why `with` never shadows a `let`:

```nix
let a = 1; in with { a = 2; }; a        # 1: the let wins
with { a = "outer"; }; with { a = "inner"; }; a   # "inner"
```

- A variable's value depends only on where it is written (lexical scope), never on where it is evaluated.
- The REPL's scope can be extended with CLI args and `:a`/`:l`, but that's a REPL feature, not part of the language.

## Lookup paths: `<…>`
Syntax: `<identifier[/identifier…]>`

```nix
<nixpkgs>        # e.g. /nix/var/nix/profiles/per-user/root/channels/nixpkgs
<nixpkgs/nixos>  # …/channels/nixpkgs/nixos
```

- It desugars to `builtins.findFile builtins.nixPath "nixpkgs"`.
- `builtins.nixPath` is a list of `{ prefix; path; }` entries. It comes from `NIX_PATH`, `-I`, or the `nix-path` setting. `path` can be a directory, a file, a URL tarball, `channel:nixpkgs-unstable`, or `flake:github:…`.
- Lookup paths depend on the environment, so they're **impure**. Pinned sources (`fetchTarball` with a hash, or flakes) are preferred for reproducibility.

## See also
- [syntax.md](syntax.md): `let`, `rec`, `with`, and function syntax
- [builtins.md](builtins.md): `findFile`, `nixPath`, `fetchTarball`
- [../05-flakes/](../05-flakes/): a pinned alternative to `NIX_PATH`

---
Sources:
- <https://nix.dev/manual/nix/2.35/language/scope.html>
- <https://nix.dev/manual/nix/2.35/language/constructs/lookup-path.html>
