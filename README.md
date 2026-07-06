# Nix Training

🌐 Read this in other languages: [🇺🇸 English](README.md) | [🇧🇷 Português](README.pt-br.md)

Notes and tutorials for our Nix training, originally created for [Gambiconf
2026](https://gambiconf.dev/ "Gambiconf 2026").

## What is Nix?

Nix is a **purely functional package manager**. It treats packages like values in a functional language: they are built by side-effect-free functions and never change after they are built. Each package lives in its own directory in the **Nix store**:

```
/nix/store/q06x3jll2yfzckz2bzqak089p43ixkkq-firefox-33.1/
           └─ hash of the full build dependency graph ─┘
```

That one idea leads to the rest:

| Property | Why it holds |
|---|---|
| **Multiple versions side by side** | different inputs → different hash → different path. No "DLL hell". |
| **Complete dependencies** | no global `/usr/lib`. If it builds, every dependency was declared. Runtime deps are found by scanning outputs for store hashes. |
| **Multi-user** | unprivileged users install safely, shared paths are built once, and there's no way to trojan another user's packages |
| **Atomic upgrades & rollbacks** | nothing is overwritten. A profile symlink flips atomically, and `--rollback` flips it back. |
| **Garbage collection** | uninstalling only unlinks. `nix-collect-garbage` removes what nothing uses. |
| **Transparent source/binary deployment** | builds are described from source, but Nix first checks a binary cache (`cache.nixos.org/<hash>.narinfo`) |
| **Dev environments** | `nix-shell` / `nix develop` drop you into a package's exact build environment |
| **NixOS** | the same model applied to a whole Linux system: `/etc`, services, boot, with system-wide rollbacks |

Nix runs on Linux, macOS and even Windows [Through NixOS-WSL](https://github.com/nix-community/NixOS-WSL "Through WSL").

## Modules

| # | Module | You'll learn |
|---|---|---|
| 01 | [Nix Language](01-nix-language/README.md) | types, syntax, operators, scoping, strings and context, builtins |
| 02 | [Nix Store](02-nix-store/README.md) | file system objects, store objects and paths, store types, profiles, GC, substituters |
| 03 | [Derivations](03-derivations/README.md) | `derivation`, advanced attributes, IFD, remote builds, debugging |
| 04 | [Shells](04-shells/README.md) | `nix-shell -p`, `shell.nix`, `nix develop`, shebang scripts |
| 05 | [Flakes](05-flakes/README.md) | `flake.nix`, inputs/outputs, `flake.lock`, flakerefs, the new CLI |
| 06 | [Nixpkgs](06-nixpkgs/README.md) | `callPackage`, packaging, `stdenv`, overrides and overlays |
| 07 | [NixOS](07-nixos/README.md) | system configuration, VMs, the module system, VM integration tests |
| 08 | [Declarative Infra](08-declarative-infra/README.md) | nixos-anywhere + disko, Terraform, running a binary cache |

## How to use this repo

- Work through the modules **in order**. Each README gives a reading order for its notes and links to the next module.
- Every note ends with the upstream **Source** links. The notes are condensed summaries, and the manual remains the authority.
- Nix manual pages are cited at version **2.34**.
- Try the examples in `nix repl` or a scratch directory as you go.

---
Source: <https://nix.dev/manual/nix/2.34/introduction.html>
