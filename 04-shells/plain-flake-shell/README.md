# JSON tools with `nix develop` · 10 minutes

Run from this directory:

```sh
nix develop
printf '%s\n' "$REPORT_TITLE"
jq -r .title site.json
bash report.sh
jq -r -f render.jq site.json > index.html
exit
```

Expected: the hook prints suggested commands, `REPORT_TITLE` is `Gambiconf training`, the report lists the title and three topics, and `index.html` appears in your **working directory**. It uses the same fixture and renderer as the derivation exercise.

Run a command without opening an interactive shell:

```sh
nix develop --command bash report.sh
nix develop --command bash -c 'jq -r -f render.jq site.json > index.html'
```

`devshell.nix` uses `mkShellNoCC`: jq is the only extra tool, with no compiler, language package manager or background service. The supplied lock reuses the course's nixpkgs pin. First entry can download missing environment dependencies; subsequent entry reuses them.

## Experiments

- Change `REPORT_TITLE`, exit, and re-enter. Observe the new environment variable.
- Edit `site.json` and rerun the renderer. No store build is required to edit workspace files.
- Exit and inspect `command -v jq` and `REPORT_TITLE`. A pre-existing host jq can remain; leaving the shell removes its environment additions, not host-installed tools.
- Temporarily remove jq from `packages`. `nix develop` can inherit host tools, so a successful host-assisted command is not a sandboxed build. Compare with module 03's missing-dependency failure.

## Package build environments

From `03-derivations/01-gnu-hello/`, run `nix develop .#hello`. Unlike this tool-only shell, that environment contains a compiler and Hello's build dependencies. These should already be available after module 03.

**Next:** optional [devenv comparison](../devenv-shell/README.md).

---
Sources:
- <https://nix.dev/manual/nix/2.34/command-ref/new-cli/nix3-develop.html>
- <https://nixos.org/manual/nixpkgs/unstable/#sec-pkgs-mkShell>
