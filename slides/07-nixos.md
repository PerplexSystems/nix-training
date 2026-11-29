---
marp: true
theme: nix-training
paginate: true
size: 16:9
title: "07 - NixOS"
description: "Modules, system closures, service tests, generations, and rollback"
---

<!-- _class: title -->
<!-- Source: ../07-nixos/README.md#07-nixos -->

# 07 - NixOS

## Build and activate an operating system as a closure

<!-- Presenter: NixOS applies the package dependency model to the whole system. -->

---

<!-- _class: section -->
<!-- Source: ../07-nixos/README.md#07-nixos -->

# A system is more than a package list

The evaluated configuration selects one immutable system closure:

- packages and command paths
- generated files under `/etc`
- users and permissions
- service units and configuration
- kernel, initrd, and boot settings

```text
configuration -> evaluation -> system closure -> activation
```

`nixosConfigurations.<host>` exposes the evaluated system through a flake.

<!-- Presenter: Activation points the machine at a closure assembled in the store. -->

---

<!-- Source: ../07-nixos/web-server/README.md#0-3-minutes-inspect-the-configuration -->

# `nixosSystem` starts the import graph

```nix
mkLab = system: nixpkgs.lib.nixosSystem {
  inherit system;
  modules = [ ./configuration.nix ];
};
```

```nix
imports = [
  ./guest.nix
  ./disk.nix
  ./web-server.nix
];
```

The lab exposes `web-lab-x86_64` and `web-lab-aarch64`.

<!-- Presenter: Follow imports before reading individual option definitions. -->

---

<!-- Source: ../07-nixos/module-system.md#key-ideas -->

# Modules declare, define, and merge options

```nix
options.site.enable = lib.mkOption {
  type = lib.types.bool;
  default = false;
};

config = lib.mkIf config.site.enable {
  services.nginx.enable = true;
};
```

- Types validate definitions and control merging
- Lists concatenate; attribute sets merge
- Conflicting scalar definitions fail
- `mkDefault` and `mkForce` adjust priority
- `config` is the lazy merged result of all modules

<!-- Presenter: Use mkIf for config-dependent definitions to avoid recursive conditionals. -->

---

<!-- _class: section -->
<!-- Source: ../07-nixos/web-server/README.md#0-3-minutes-inspect-the-configuration -->

# Data becomes a served system artifact

```text
site.json
   |
site.nix + render.jq
   |
training-site derivation
   |
services.nginx.virtualHosts.training.root
   |
NixOS system closure
```

```nix
root = site;
networking.firewall.allowedTCPPorts = [ 80 ];
```

The page is generated during the build, not at nginx startup.

<!-- Presenter: A store reference connects the content derivation to the service and system closure. -->

---

<!-- Source: ../07-nixos/configuration.md#build-then-activate -->

# Build and activation are separate decisions

| Action | Effect |
|---|---|
| `build` | Build only |
| `test` | Activate temporarily; keep boot default |
| `switch` | Activate and select for future boots |
| `boot` | Select for next boot; do not activate now |

```sh
host="web-lab-$(uname -m)"
nix build ".#nixosConfigurations.$host.config.system.build.toplevel"
sudo nixos-rebuild switch --offline --flake ".#$host"
```

<!-- Presenter: Build is the safe inspection step; switch changes the running machine. -->

---

<!-- _class: demo -->
<!-- Source: ../07-nixos/vm-testing.md#integration-testing-with-nixos-vms -->

# Test readiness and behavior

```python
start_all()
server.wait_for_unit("nginx.service", timeout=60)
server.wait_for_open_port(80, timeout=30)
client.wait_until_succeeds(
    "curl --fail --silent http://server/ | grep -F 'NixOS'",
    timeout=60,
)
```

The two-machine test covers:

- service readiness
- network port readiness
- client-visible generated content
- firewall and document root together

<!-- Presenter: An active unit alone is not proof that clients can use the service. -->

---

<!-- _class: exercise -->
<!-- Source: ../07-nixos/web-server/README.md#3-9-minutes-activate-version-one -->

# Generation V1: activate and observe

```sh
sudo nixos-rebuild switch --offline --flake ".#$host"
systemctl status nginx --no-pager
curl --fail http://localhost/
readlink /run/current-system
```

Expected heading: `Hello, Gambiconf!`

Record the current system path. It includes the selected page, nginx configuration, and service definitions.

<!-- Presenter: Keep V1 and V2 switches adjacent so rollback selects the intended generation. -->

---

<!-- _class: exercise -->
<!-- Source: ../07-nixos/web-server/README.md#9-15-minutes-change-the-page -->

# Generation V2: change one source value

Edit only the title in `site.json` to `Version two`.

```sh
sudo nixos-rebuild switch --offline --flake ".#$host"
curl --fail http://localhost/
readlink /run/current-system
```

Observe:

- a new heading
- a different site derivation
- a different system store path
- V1 remains available as the previous generation

<!-- Presenter: JSON normalization means whitespace-only edits do not invalidate the prepared version. -->

---

<!-- _class: exercise -->
<!-- Source: ../07-nixos/web-server/README.md#15-20-minutes-roll-back -->

# Roll back the system generation

```sh
sudo nixos-rebuild switch --rollback --flake ".#$host"
curl --fail http://localhost/
readlink /run/current-system
```

Expected:

- V1 heading returns
- V1 system path returns
- the running service uses the prior closure

Rollback changes the selected system generation. It does not rebuild from the edited source.

<!-- Presenter: Verify both content and current-system, not only command success. -->

---

<!-- Source: ../07-nixos/web-server/README.md#20-23-minutes-explain-what-changed -->

# Know the rollback boundary

Rollback restores declarative system artifacts selected by the generation.

It does **not** restore:

- `site.json` in the workspace
- databases or arbitrary mutable service data
- files outside the system closure
- the previous `flake.lock` or workspace files

A later rebuild still reads the edited `site.json` and can recreate V2.

`system.stateVersion` is a compatibility baseline, not an update mechanism.

<!-- Presenter: Separate configuration rollback from application-data recovery and source control. -->

---

<!-- _class: recap -->
<!-- Source: ../07-nixos/README.md#23-minute-workshop-capstone -->

# NixOS operating model

1. `nixosSystem` evaluates an imported module graph.
2. Typed options merge into one lazy configuration.
3. Packages, files, and services form a system closure.
4. Build before choosing `test`, `switch`, or `boot`.
5. Test externally visible behavior after readiness.
6. Generations make system rollback fast and explicit.
7. Back up mutable data separately.

<!-- Presenter: Close by tracing source to derivation to service to generation. -->
