# Remote Builds & Tuning Parallelism

> Nix can forward builds to other machines over SSH, for more parallelism or to build for another platform. Locally, `max-jobs` × `cores` sets how hard your CPU works.

## Remote builders
### Requirements on the remote machine
- Nix installed, `sshd` running, and reachable over SSH
- your public key in `/etc/ssh/authorized_keys.d/<user>` (or `~/.ssh/authorized_keys`)
- the SSH user listed in the remote's `trusted-users`

### Test the connection
```sh
nix store info --store ssh://username@mac
nix store info --store 'ssh://username@mac?ssh-key=/home/alice/my-key'
```
- On multi-user installs, **the daemon (root) makes the SSH connection**. So root needs SSH access, and the key **must not have a passphrase**. Check with `sudo su` and then `ssh mac`.
- `bash: nix: command not found` means Nix isn't on the `PATH` of *non-interactive* shells on the remote.

### Use them
```sh
nix build --impure \
  --expr '(with import <nixpkgs> { system = "x86_64-darwin"; }; runCommand "foo" {} "uname > $out")' \
  --builders 'ssh://mac x86_64-darwin'
cat result   # Darwin
```
Permanent use, in `nix.conf` (then restart the daemon):
```
builders = ssh://mac x86_64-darwin ; ssh://beastie x86_64-freebsd
builders = @/etc/nix/machines      # the default: read the list from a file
```
Related: `builders-use-substitutes = true` lets builders fetch from caches themselves, and `max-jobs = 0` makes the local machine only dispatch.

## `max-jobs` vs `cores`
- **`max-jobs`**: how many *derivations* build at once. `0` means none locally (only substitute or build remotely).
- **`cores`**: a hint for how many cores *each* build uses. It becomes `NIX_BUILD_CORES` (`0` means all cores). The build script has to honor it, as `make -j$NIX_BUILD_CORES` does.
- Worst-case load = `max-jobs × NIX_BUILD_CORES`.

On a 24-core machine:

| max-jobs | cores | Max procs | Verdict |
|---|---|---|---|
| 1 | 24 | 24 | one big build at a time; wasted if a build can't parallelize |
| 4 | 6 | 24 | balanced ✅ |
| 12 | 6 | 72 | oversold: heavy context switching |
| 24 | 1 | 24 | never oversold, but big builds crawl |
| 24 | 0 | 576 | massively oversold |

## See also
- [advanced-attributes.md](advanced-attributes.md): `preferLocalBuild`, `requiredSystemFeatures`
- [../02-nix-store/store-types.md](../02-nix-store/store-types.md): `ssh://` vs `ssh-ng://`
- [../08-declarative-infra/](../08-declarative-infra/README.md)

---
Sources:
- <https://nix.dev/manual/nix/2.35/advanced-topics/distributed-builds.html>
- <https://nix.dev/manual/nix/2.35/advanced-topics/cores-vs-jobs.html>
