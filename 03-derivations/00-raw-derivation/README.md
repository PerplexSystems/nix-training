# A raw derivation - 10 minutes

From this directory:

```sh
nix derivation show
nix build -L
cat result
readlink result
```

Expected: a JSON description containing the builder, arguments, environment,
inputs, and predicted output, followed by an output containing
`Hello from a derivation!`. The output is a **file**, not a directory.

Open `greeting.nix`. `system` comes from the flake's per-system scaffold, and the builder is Bash in the store. Its builtin `printf` needs no external command or `PATH`. `GREETING` becomes an environment variable; Nix supplies `$out`.

Change `GREETING`, inspect `nix derivation show`, then build again. Both the derivation and output paths change. An unchanged build reuses its result.

Keep this pipeline in view:

```text
Nix expression --evaluate/instantiate--> .drv build plan --realise--> output
```

The `.drv` is not a compiled executable and is not the output. It is the
store-resident build plan Nix can schedule, substitute, or execute.

**Troubleshoot:** replace the build command with `exit 1`, run `nix build -L`, and inspect the failure. Restore the command before continuing. Host paths such as `/bin/sh` are not a portable substitute for a declared builder in the store.

**Next:** [GNU Hello](../01-gnu-hello/README.md).

---
Source: <https://nix.dev/manual/nix/2.34/language/derivations.html>
