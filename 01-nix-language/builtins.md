# Built-in Functions

> Every primitive lives in the global `builtins` set. A few are also bound at the top level. This note groups the most useful ones. The manual has the full list of ~120.

**Available without the `builtins.` prefix:** `derivation`, `derivationStrict`, `abort`, `baseNameOf`, `break`, `dirOf`, `false`, `fetchGit`, `fetchMercurial`, `fetchTarball`, `fetchTree`, `fromTOML`, `import`, `isNull`, `map`, `null`, `placeholder`, `removeAttrs`, `scopedImport`, `throw`, `toString`, `true` (the list in the [2.35 manual](https://nix.dev/manual/nix/2.35/language/builtins.html)).

## By category

**Importing & files**
- `import path`: evaluate a `.nix` file (or a directory's `default.nix`). It's a regular function. The imported file can't see the caller's variables.
- `readFile`, `readDir`, `readFileType`, `pathExists`, `hashFile`
- `toFile name text`: write a string to the store and get its path. Handy for inline builder scripts.
- `path { path; name?; filter?; sha256?; }`: add a local path to the store with a custom name and filter. **Prefer it over `filterSource`**, whose output name depends on the unfiltered input and causes needless rebuilds.

**Fetching**
- `fetchTarball url` (or `{ url; sha256; }`): download and unpack. It is cached for `tarball-ttl`, 1h by default. Pin with `sha256`.
- `fetchGit { url; rev?; ref?; submodules?; … }`, `fetchurl`, `fetchTree`, `fetchClosure`
- `getFlake "ref"`: needs the `flakes` feature, and a locked ref unless you pass `--impure`.

**Attribute sets**
`attrNames` (sorted), `attrValues`, `hasAttr`, `getAttr`, `removeAttrs`, `intersectAttrs`, `listToAttrs [ { name; value; } ]`, `mapAttrs (n: v: …)`, `catAttrs`, `zipAttrsWith`, `functionArgs`

**Lists**
`map`, `filter`, `elem`, `elemAt`, `head`, `tail`, `length`, `concatLists`, `concatMap`, `genList`, `sort`, `partition`, `groupBy`, `all`, `any`, `foldl' op init list` (strict left fold)

**Strings**
`toString`, `stringLength`, `substring`, `replaceStrings`, `split`, `match` (POSIX regex), `concatStringsSep`, `hashString`, `toJSON` / `fromJSON`, `fromTOML`, `toXML`, `parseDrvName`, `compareVersions`, `splitVersion`

**Types & math**
`typeOf`, `isAttrs`, `isList`, `isString`, `isPath`, `isInt`, `isFloat`, `isBool`, `isFunction`, `isNull`, `add`, `sub`, `mul`, `div`, `lessThan`, `ceil`, `floor`, `bitAnd`, `bitOr`, `bitXor`

**Evaluation control & debugging**
- `trace msg value`, `traceVerbose`, `warn msg value`: print to stderr and return `value`
- `seq a b` forces `a` to weak head normal form. `deepSeq a b` forces it fully.
- `tryEval e` returns `{ success; value; }`. It catches only `throw` and `assert`, and only shallowly, so combine it with `deepSeq`.
- `throw` (catchable) vs `abort` (not catchable)
- `break`: drop into the debugger when running with `--debugger`

**Store & derivations**
`derivation`, `placeholder "out"`, `storePath`, `storeDir`, `outputOf`, `genericClosure`, `getContext` / `hasContext` / `unsafeDiscardStringContext` / `appendContext`

**Environment (impure)**
`currentSystem`, `currentTime`, `getEnv`, `nixPath`, `findFile`, `nixVersion`, `langVersion`

## Examples
```nix
builtins.attrNames { y = 1; x = 2; }                   # [ "x" "y" ]
builtins.foldl' (acc: x: acc + x) 0 [ 1 2 3 ]          # 6
builtins.listToAttrs [ { name = "a"; value = 1; } ]    # { a = 1; }
builtins.mapAttrs (n: v: v * 2) { a = 1; b = 2; }      # { a = 2; b = 4; }
(builtins.tryEval (throw "boom")).success              # false
builtins.trace "evaluating x" 42                       # prints trace, returns 42
```

## See also
- [../03-derivations/derivations.md](../03-derivations/derivations.md): `derivation`
- [../03-derivations/debugging.md](../03-derivations/debugging.md): `trace` and the debugger in practice

---
Source: <https://nix.dev/manual/nix/2.35/language/builtins.html>
