# 07 · NixOS

NixOS applies the same dependency model to a system: packages, `/etc`, services, users and boot configuration. A flake exposes systems through `nixosConfigurations.<name>`.

**Prerequisites:** [06 · Nixpkgs](../06-nixpkgs/README.md). Flakes have been the course interface since module 00.

## 23-minute workshop capstone

Use the standalone [web-server lab](web-server/README.md) inside the updated training image:

1. Inspect its flake and imported modules.
2. Switch to a system serving the static page from module 03.
3. Change the page to the prebuilt second version and switch again.
4. Roll back and observe the original page and system generation.

The image preloads the core sources and tools, the optional `icat` exercise, and `nixos-rebuild`. Boot with at least 2 GiB RAM before starting the lab (`make run VM_MEMORY=2048`). The core package/shell exercises, `icat`, and this switch/rollback workflow are checked offline by the image workflow. The optional devenv extension is not preloaded.

The [two-machine integration test](vm-testing.md) is a short instructor
walkthrough in the core workshop. Run it on a prewarmed Linux host rather than
nested inside the training guest.

## Extended reading order

1. [configuration.md](configuration.md): system outputs, building versus activation, and VM entry points.
2. [module-system.md](module-system.md): options, types, merging and imports.
3. [vm-testing.md](vm-testing.md): an optional two-machine service test using the same web module.

**Next:** [08 · Declarative infrastructure](../08-declarative-infra/README.md): deploy a flake-based configuration to a real target.

---
Sources:
- <https://nix.dev/tutorials/nixos/nixos-configuration-on-vm.html>
- <https://nix.dev/tutorials/module-system/deep-dive.html>
- <https://nix.dev/tutorials/nixos/integration-testing-using-virtual-machines.html>
