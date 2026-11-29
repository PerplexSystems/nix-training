# Glossary

Words you will meet in the first hour of the course. Each entry quotes the
official definition word for word and then adds one plain-language line of our
own, marked **In this course**. Omitted text is marked with `…`.

Quoted material keeps its original license: the
[Nix Reference Manual](https://nix.dev/manual/nix/2.35/) is LGPL-2.1,
[nix.dev](https://nix.dev/) is CC-BY-SA-4.0, and the
[NixOS manual](https://nixos.org/manual/nixos/unstable/) is MIT. Follow the
links for the full text.

## Nix and its language

**Nix**

> Nix is a purely functional package manager. This means that it treats packages like values in a purely functional programming language — packages are built by functions that don’t have side-effects, and they never change after they have been built.
>
> — [Nix Reference Manual 2.35, Introduction](https://nix.dev/manual/nix/2.35/introduction.html)

In this course: the tool behind every `nix …` command you run.

**Nix language**

> The Nix language is designed for conveniently creating and composing derivations – precise descriptions of how contents of existing files are used to derive new files. It is a domain-specific, purely functional, lazily evaluated, dynamically typed programming language.
>
> — [nix.dev, Nix language basics](https://nix.dev/tutorials/nix-language)

In this course: the language of every `.nix` file. Module 01 teaches enough of it to read package recipes.

**Nix expression**

> A syntactically valid use of the Nix language.
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

In this course: `hello.nix`, `flake.nix`, and anything you type into `nix repl`.

**Nixpkgs**

> The largest, most up-to-date software distribution in the world, and written in the Nix language.
>
> — [nix.dev, Nix language basics](https://nix.dev/tutorials/nix-language)

In this course: the `nixpkgs` input that every exercise flake locks.

## Building

**derivation**

> A derivation can be thought of as a pure function that produces new store objects from existing store objects.
>
> Derivations are implemented as operating system processes that run in a sandbox. This sandbox by default only allows reading from store objects specified as inputs, and only allows writing to designated outputs to be captured as store objects.
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

In this course: a build recipe. Module 03 inspects one before building it.

**instantiate**

> Translate a derivation expression into a store derivation.
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

In this course: the step that writes a `.drv` file. `nix derivation show` prints it.

**realise**

> Ensure a store path is valid.
>
> This can be achieved by:
>
> - Fetching a pre-built store object from a substituter
> - Building the corresponding store derivation
> - Delegating to a remote machine and retrieving the outputs
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

In this course: what `nix build` does. It either downloads or builds.

**fixed-output derivation (FOD)**

> A store derivation where a cryptographic hash of the output is determined in advance using the `outputHash` attribute, and where the `builder` executable has access to the network.
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

In this course: what `fetchurl` produces. The `sha256` in `hello.nix` is the hash declared in advance.

**purity**

> The assumption that equal Nix derivations when run always produce the same output. This cannot be guaranteed in general (e.g., a builder can rely on external inputs such as the network or the system time) but the Nix model assumes it.
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

In this course: this is why we never promise bit-for-bit reproducibility.

## The store

**store**

> The Nix store is an abstraction to store immutable file system data (such as software packages) that can have dependencies on other such data.
>
> — [Nix Reference Manual 2.35, Nix Store](https://nix.dev/manual/nix/2.35/store/index.html)

In this course: usually the `/nix/store` directory.

**store object**

> A store object consists of a file system object, references to other store objects, and other metadata. It can be referred to by a store path.
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

**store path**

> The location of a store object in the file system, i.e., an immediate child of the Nix store directory.
>
> Example: `/nix/store/jf6gn2dzna4nmsfbdxsd7kwhsk6gnnlr-git-2.38.1`
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

In this course: the target of the `result` symlink that `nix build` creates.

**reference**

> An edge from one store object to another.
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

**closure**

> The closure of a store path is the set of store paths that are directly or indirectly “reachable” from that store path; that is, it’s the closure of the path under the references relation. For a package, the closure of its derivation is equivalent to the build-time dependencies, while the closure of its output path is equivalent to its runtime dependencies. For correct deployment it is necessary to deploy whole closures, since otherwise at runtime files could be missing.
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

In this course: `nix path-info --recursive ./result` lists it.

**substituter**

> An additional store from which Nix can obtain store objects instead of building them. Often the substituter is a binary cache, but any store can serve as substituter.
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

In this course: `cache.nixos.org` is why most builds finish in seconds.

**profile**

> A symlink to the current user environment of a user, e.g., `/nix/var/nix/profiles/default`.
>
> — [Nix Reference Manual 2.35, Glossary](https://nix.dev/manual/nix/2.35/glossary.html)

In this course: NixOS system generations work the same way. Switching a symlink is what makes rollback instant.

## Flakes

**flake**

> Flakes are the unit for packaging Nix code in a reproducible and discoverable way. They can have dependencies on other flakes, making it possible to have multi-repository Nix projects.
>
> — [Nix Reference Manual 2.35, `nix flake`](https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-flake.html)

> `flake.nix` is a file that declares inputs and outputs with a standard structure.
>
> — [nix.dev, Flakes](https://nix.dev/concepts/flakes.html)

In this course: every exercise directory is a flake.

**flake.lock**

> Inputs specified in `flake.nix` are typically “unlocked” in the sense that they don’t specify an exact revision. To ensure reproducibility, Nix will automatically generate and use a lock file called `flake.lock` in the flake’s directory.
>
> — [Nix Reference Manual 2.35, `nix flake`, Lock files](https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-flake.html#lock-files)

In this course: keep every supplied lock unchanged during the workshop.

## NixOS

**NixOS**

> A Linux distribution that can be configured fully declaratively and is based on Nix and Nixpkgs.
>
> — [nix.dev, Nix language basics](https://nix.dev/tutorials/nix-language)

**NixOS module**

> Each NixOS module is a file that handles one logical aspect of the configuration, such as a specific kind of hardware, a service, or network settings. A module configuration does not have to handle everything from scratch; it can use the functionality provided by other modules for its implementation. Thus a module can declare options that can be used by other modules, and conversely can define options provided by other modules in its own implementation.
>
> — [NixOS manual, Writing NixOS Modules](https://nixos.org/manual/nixos/unstable/#sec-writing-modules)

In this course: `web-server.nix` in module 07 is a module that defines nginx options.

**rollback**

> After running `nixos-rebuild` to switch to a new configuration, you may find that the new configuration doesn’t work very well. In that case, there are several ways to return to a previous configuration.
>
> — [NixOS manual, Rolling Back Configuration Changes](https://nixos.org/manual/nixos/unstable/#sec-rollback)

In this course: `sudo nixos-rebuild switch --rollback` in the capstone lab.
