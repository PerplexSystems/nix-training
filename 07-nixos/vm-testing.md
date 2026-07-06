# Integration Testing with NixOS VMs

> `pkgs.testers.runNixOSTest` boots one or more NixOS VMs from declarative configs and drives them with a Python script. The tests are reproducible, cacheable, and CI-friendly (given KVM).

## Pattern
```nix
let
  nixpkgs = fetchTarball "https://github.com/NixOS/nixpkgs/tarball/nixos-23.11";
  pkgs = import nixpkgs { config = {}; overlays = []; };
in
pkgs.testers.runNixOSTest {
  name = "minimal-test";

  nodes.machine = { config, pkgs, ... }: {
    users.users.alice = {
      isNormalUser = true;
      extraGroups = [ "wheel" ];
      packages = with pkgs; [ firefox tree ];
    };
    system.stateVersion = "23.11";
  };

  testScript = ''
    machine.wait_for_unit("default.target")
    machine.succeed("su -- alice -c 'which firefox'")
    machine.fail("su -- root -c 'which firefox'")
  '';
}
```
```sh
nix-build minimal-test.nix
```
- `name`: the test name
- `nodes.<name>`: a NixOS module per VM. In Python, the node name becomes an object (`machine`, `server`, …).
- `testScript`: Python code with root access to every node. It can also be a function `{ nodes, ... }: ''…''`.

## Multi-machine example
```nix
nodes.server = { ... }: {
  networking.firewall.allowedTCPPorts = [ 80 ];
  services.nginx = { enable = true; virtualHosts."server" = {}; };
};
nodes.client = { pkgs, ... }: { environment.systemPackages = [ pkgs.curl ]; };
testScript = ''
  server.wait_for_unit("default.target")
  client.wait_for_unit("default.target")
  client.succeed("curl http://server/ | grep -o \"Welcome to nginx!\"")
'';
```
Nodes reach each other by name on a virtual network.

## Interactive debugging
```sh
$(nix-build -A driverInteractive minimal-test.nix)/bin/nixos-test-driver
>>> start_all()            # or machine.start()
>>> test_script()          # run the whole script
>>> machine.shell_interact()
```

## Re-running a passing test
Results are cached in the store, so an unchanged test won't run again. To force a re-run:
```sh
result=$(readlink -f ./result) rm ./result && nix-store --delete $result
```
(`nix-store --delete ./result` fails because the `result` symlink is itself a GC root.)

## Notes
- CI needs hardware virtualization (KVM). Many hosted runners don't have it, but there are workarounds.
- nixpkgs' own `nixos/tests/` directory is a large collection of examples.

## See also
- [configuration.md](configuration.md), [module-system.md](module-system.md)
- [../05-flakes/flake-schema.md](../05-flakes/flake-schema.md): expose tests as `checks.<system>.*`

---
Source: <https://nix.dev/tutorials/nixos/integration-testing-using-virtual-machines.html>
