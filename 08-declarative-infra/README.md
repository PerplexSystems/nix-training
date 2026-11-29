# 08 · Declarative Infrastructure

> **Advanced follow-up:** this module is not part of the three-hour workshop.
> It involves privileged remote access, disk installation, cloud state and
> billing, signing keys, and public services. Use a separate sandbox with
> reviewed plans, explicit teardown, and rollback procedures.

This module puts everything together: **provision machines, install NixOS on them, deploy updates, and share build results** across a fleet, all from version-controlled Nix code.

**Prerequisites:** [07 · NixOS](../07-nixos/README.md), plus [02 · Store](../02-nix-store/README.md) for caching concepts

## Reading order
1. [remote-deployment.md](remote-deployment.md): `disko` + `nixos-anywhere` to install over SSH, `nixos-rebuild --target-host` to update
2. [terraform.md](terraform.md): provision AWS instances from a NixOS AMI and deploy configs with `terraform apply`
3. [binary-cache-server.md](binary-cache-server.md): a signed HTTP(S) cache with `nix-serve` + nginx

Related notes in earlier modules:
- [../02-nix-store/substituters.md](../02-nix-store/substituters.md): consuming caches over HTTP and SSH
- [../03-derivations/distributed-builds.md](../03-derivations/distributed-builds.md): remote builders and `max-jobs`/`cores`

## The big picture
```
 git repo (flake / npins-pinned Nix)
   │ nixos-rebuild / nixos-anywhere / terraform
   ▼
 target hosts ◀── substitute ── binary cache ◀── push ── CI / remote builders
```

---
Sources:
- <https://nix.dev/tutorials/nixos/provisioning-remote-machines.html>
- <https://nix.dev/tutorials/nixos/deploying-nixos-using-terraform.html>
- <https://nix.dev/tutorials/nixos/binary-cache-setup.html>
