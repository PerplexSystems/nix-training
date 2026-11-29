# Integration testing with NixOS VMs

The web-server flake includes an optional **two-machine test**, separate from
the system switch lab. `testers.runNixOSTest` boots a server using the same
`web-server.nix` module and a client that requests the page through the virtual
network.

In the three-hour workshop, read `test.nix` and identify `nodes`,
`testScript`, service readiness, port readiness, and the client assertion. The
instructor may demonstrate the build on a prewarmed Linux host with KVM. Do not
run it nested inside the training guest.

From `web-server/`, on a matching Linux builder with KVM:

```sh
nix flake check -L
```

The complete [test.nix](web-server/test.nix) waits for nginx and port 80, then checks the actual HTML from the client. This exercises the service, document root and firewall together, rather than merely checking that a process exists.

## Interactive driver

On x86_64 Linux:

```sh
nix build .#checks.x86_64-linux.web.driverInteractive --out-link result-driver
./result-driver/bin/nixos-test-driver
```

Use `checks.aarch64-linux.web.driverInteractive` on ARM64 Linux. At the Python prompt:

```python
start_all()
test_script()
server.shell_interact()
```

Successful test derivations are cached. To rerun the same test, `nix build .#checks.x86_64-linux.web --rebuild -L` rebuilds the test output; changing its script also produces a new derivation.

## Image acceptance checks

The repository's image workflow additionally boots the **actual qcow2 image**, verifies login and sudo, runs the core package and shell exercises offline, switches to two versions of the web configuration, and rolls back. See `scripts/check-vm-image.sh`, `scripts/check-workshop.sh` and `scripts/check-web-lab.sh`.

These checks run outside the guest's interactive lesson. ARM CI without KVM uses QEMU emulation, so it can take longer than the native Linux integration test.

After each switch, image acceptance waits up to 120 seconds for the expected HTTP heading. An active nginx unit alone is not a readiness signal. A failed check reports its phase, command and exit status, the last HTTP response or curl error, nginx status/journal, and the VM console log. Persistent HTTP failures still fail the run; rebuild and generation assertions are not retried.

---
Source: <https://nix.dev/tutorials/nixos/integration-testing-using-virtual-machines.html>
