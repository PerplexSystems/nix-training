# The same workspace with devenv - optional, 5-10 minutes

In the three-hour workshop, compare `devenv.nix` with the plain shell's
`devshell.nix`. Identify `packages`, `env`, named `scripts`, and the startup
hook. Running the commands below is optional because devenv's additional input
graph is not included in the minimal offline image.

From this directory:

```sh
nix develop --no-pure-eval
report
render > index.html
exit
nix develop --no-pure-eval --command report
```

Expected: the same title, topics and HTML as the plain flake shell. `devenv.nix` adds named scripts, an environment variable and a startup message; the flake exposes it as a `devShell` through `devenv.lib.mkShell`. No separate devenv installation is needed for these commands.

The integration needs `--no-pure-eval` to discover the project working directory. This is specific to this example; the plain shell uses normal pure flake evaluation. `follows` makes devenv use our nixpkgs input. We disable implicit containers and use a compiler-free environment.

**Change:** add another topic to `site.json` and run `report` again. Then change the startup message in `devenv.nix` and re-enter.

**Troubleshoot:** try without `--no-pure-eval` and read the root-directory error. Also make sure your current directory is this exercise: the scripts intentionally read workspace files relative to it.

Devenv has its own framework and transitive inputs. A small `packages` list does not make its cold start as small as the plain shell's. Use this comparison after warming its inputs; it is not part of the minimal-download core lab or the default VM preload.

---
Sources:
- <https://devenv.sh/guides/using-with-flakes/>
- <https://devenv.sh/scripts/>
