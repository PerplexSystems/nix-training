# Import From Derivation (IFD)

> When evaluation needs to *read* a build output, Nix must stop evaluating, build it, and then continue. That is IFD. It is powerful, and it is slow.

## What triggers IFD
Passing a value that refers to a derivation output to any builtin that reads the file system:
`import`, `builtins.readFile`, `readFileType`, `readDir`, `pathExists`, `filterSource`, `path { path = …; }`, `hashFile`, `scopedImport`.

## Example
```nix
# IFD.nix
let
  drv = derivation {
    name = "hello";
    builder = "/bin/sh";
    args = [ "-c" "echo -n hello > $out" ];
    system = builtins.currentSystem;
  };
in "${builtins.readFile drv} world"
```
```sh
$ nix-instantiate IFD.nix --eval --read-write-mode
building '/nix/store/…-hello.drv'...
"hello world"
```

## Why it's costly
```
evaluate ─▶ derivation ─instantiate─▶ .drv ─realise─▶ store object
   ▲                                                      │
   └─────────────────────── read ◀────────────────────────┘
          (evaluation is BLOCKED until the build finishes)
```
- The evaluator is sequential, so it discovers IFD builds **one at a time**. Normally Nix computes the full build plan first and then builds everything in parallel.
- Hydra and nixpkgs forbid IFD. Disable it with `allow-import-from-derivation = false`, which guarantees that evaluation completes before any build starts.

## Typical legit uses
Generating Nix code from a lock file (e.g. `cabal2nix`, some `*2nix` tools), or reading a version string produced by a build.

## See also
- [derivations.md](derivations.md)
- [debugging.md](debugging.md)

---
Source: <https://nix.dev/manual/nix/2.34/language/import-from-derivation.html>
