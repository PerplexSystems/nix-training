# `nix-shell` vs `nix develop` (and `nix shell`)

> Both `nix-shell` and `nix develop` build a derivation's **dependencies**, not the derivation itself, and drop you into its build environment. `nix-shell` is the classic, `NIX_PATH`-based CLI. `nix develop` is the flake-based one. `nix shell` is different: it just puts packages on your `PATH`.

## Comparison
| | `nix-shell` | `nix develop` | `nix shell` |
|---|---|---|---|
| CLI generation | classic | new (experimental `nix-command`) | new |
| Input | `shell.nix` → `default.nix`, `-p`, `-E`, URL tarball | a flake installable: `.`, `nixpkgs#hello` | a flake installable |
| Environment | the derivation's env + `$stdenv/setup` sourced | the same, recorded by a modified build of the drv | only `PATH` additions |
| `shellHook` | ✅ | ✅ | ❌ |
| Default lookup | `shell.nix`, then `default.nix` | `devShells.<sys>.default`, then `packages.<sys>.default` | `packages.<sys>.default` |

## `nix-shell` essentials
```sh
nix-shell '<nixpkgs>' -A pan                 # build env of a package
nix-shell -p sqlite xorg.libX11              # ad hoc (-p also takes expressions)
nix-shell -p 'git.override { withManual = false; }'
nix-shell --pure --keep MY_VAR               # clean env, keep selected vars
nix-shell --run 'make test'                  # non-interactive
nix-shell --command 'export X=1; return'     # interactive; `return` keeps the shell open
```
Inside a package's build env, replay the build phases:
```sh
eval ${unpackPhase:-unpackPhase}; cd $sourceRoot
eval ${configurePhase:-configurePhase}
eval ${buildPhase:-buildPhase}
```
(The `${x:-x}` form runs an overridden phase string if there is one, and the default function otherwise.)

### Shebang scripts
```python
#! /usr/bin/env nix-shell
#! nix-shell -i python3 -p python3 python3Packages.prettytable
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/<rev>.tar.gz
import prettytable
```
- The first line goes to the OS. The following `#! nix-shell` lines add options (they merge), and `-i` picks the real interpreter.
- Quote any Nix expressions: `-p 'terraform.withPlugins (p: [ p.openstack ])'`.
- ⚠️ `--pure` doesn't make the *shell binary* reproducible. It comes from `NIX_BUILD_SHELL` or `<nixpkgs>`.

## `nix develop` essentials
```sh
nix develop                          # devShells.<system>.default of ./flake.nix
nix develop nixpkgs#hello            # build env of GNU Hello
nix develop --command bash -c "cmake .. && make"
nix develop --unpack | --configure | --build | --check | --install   # run one phase
nix develop --profile /tmp/env nixpkgs#hello   # save the env as a GC-rooted profile
nix develop /tmp/env                           # reuse it later, even offline
nix develop --redirect nixpkgs#glibc.dev ~/my-glibc/outputs/dev   # swap in a writable path
```
Customize the prompt with `bash-prompt`, `bash-prompt-prefix`, and `bash-prompt-suffix` in `nix.conf` or the flake's `nixConfig`.

## See also
- [ad-hoc-shells.md](ad-hoc-shells.md), [declarative-shells.md](declarative-shells.md)
- [../05-flakes/flake-schema.md](../05-flakes/flake-schema.md): `devShells` outputs

---
Sources:
- <https://nix.dev/manual/nix/2.34/command-ref/nix-shell.html>
- <https://nix.dev/manual/nix/2.34/command-ref/new-cli/nix3-develop.html>
