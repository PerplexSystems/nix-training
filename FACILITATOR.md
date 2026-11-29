# Facilitator Guide

This guide supports the instructor-led path in [WORKSHOP.md](WORKSHOP.md). The
learner clock assumes image download, QEMU boot, and SSH login have already
been tested.

## Audience and Scope

The core audience is developers familiar with a Unix shell and ordinary source
builds but new to Nix. The language segment teaches enough to read package
recipes. It deliberately excludes a complete syntax survey, overlays,
cross-compilation, distributed builds, and deployment to real machines.

The hard stop is three hours. Prefer dropping the devenv demonstration or
shortening discussion over rushing the packaging labs or rollback capstone.

## Preflight

Run this before distributing an image:

```sh
make test
```

For an interactive rehearsal:

```sh
make run
ssh -p 2222 gambi@127.0.0.1
cd ~/nix-training
```

Confirm that:

- The guest has at least 2 GiB RAM.
- `~/nix-training` is writable.
- The supplied locks are unchanged.
- Core builds and the plain shell work with guest networking restricted.
- Both specified web-system generations switch and roll back.
- Port 2222 is free for learners and port 2223 is free for acceptance checks.

Do not build the training image during the workshop. Do not depend on a cold
devenv download; the optional `icat` exercise is preloaded. Do not run the NixOS
integration test nested inside the guest.

## Timing and Hard Stops

| End | Segment | Hard stop |
|---|---|---|
| 0:10 | First build | Learners found the store path |
| 0:40 | Language | Learners can read the Hello recipe shape |
| 0:55 | Store | References and closures distinguished |
| 1:05 | Raw derivation | `.drv` and output inspected |
| 1:35 | GNU Hello | Package built and phases identified |
| 1:55 | Local site | Missing dependency diagnosed and restored |
| 2:05 | `callPackage` and check | Static-site check passes |
| 2:15 | Break ends | All core files restored |
| 2:25 | Shell | Build and development environments contrasted |
| 2:37 | devenv and VM-test demos | No student nested VM build |
| 3:00 | NixOS capstone | Version two observed, then rolled back |

## Teaching Thread

Keep returning to one question: "Which inputs determine this artifact, and
where can we observe that relationship?"

Use these comparisons:

- Nix data resembles JSON, with functions and path values added.
- A package recipe is a function from dependencies to a derivation.
- A `.drv` is a build plan, not the build result.
- A runtime closure is deployable data, not the complete build toolchain.
- A cache substitutes an already-known output; a remote builder executes work.
- A shell supports editing; a derivation produces the final artifact.
- A NixOS test builds behavior into a derivation by running QEMU machines.
- A NixOS generation selects immutable system artifacts atomically.

Do not claim that Nix automatically guarantees bit-reproducible outputs.
Reproducibility also requires deterministic source, instructions, and build
behavior.

## QEMU Notes

The image uses full-system QEMU, not user-mode emulation. KVM on Linux and HVF
on macOS accelerate compatible guests; TCG is the portable, slower fallback.
The launcher uses a disposable snapshot and binds SSH forwarding to localhost.

If boot fails, record the QEMU version, architecture, firmware path,
accelerator, and image path. Check image integrity with `qemu-img check` before
changing the command. Use `VM_FIRMWARE` when the packaged EDK2 firmware cannot
be discovered.

## Demonstration Fallbacks

- If devenv is cold, compare the two Nix files without entering the shell.
- If KVM is unavailable, read `test.nix` and show previously captured successful
  output; do not spend the workshop waiting for TCG.
- If a learner corrupts an exercise, pair them with a working VM or restart the
  disposable guest.
- If the NixOS switch is slow, continue explaining generations while it builds;
  do not change the title away from either prebuilt value.

## Extended Material

Module 05 composition, `icat`, overlays, advanced derivations, and module 08
are post-workshop material. Module 08 includes privileged, stateful, billable,
or destructive operations and requires a separate environment, reviewed plans,
credentials, teardown instructions, and rollback procedures.
