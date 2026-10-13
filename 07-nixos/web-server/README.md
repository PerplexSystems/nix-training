# A web server, two generations, and rollback · 30 minutes

Run this lab **inside the downloadable training guest**, logged in as `gambi`. It describes that guest's disk layout and credentials. It is not a configuration for your host. The directory is standalone and includes its own page recipe, fixture and lock.

The prepared image provides `/home/gambi/nix-training`, nixpkgs, the core build environments, rebuild tooling and **both exact web-system versions** used below. Boot it before starting the clock. Existing images published before this lab need rebuilding or a new release.

## 0–5 minutes: inspect the configuration

```sh
cd ~/nix-training/07-nixos/web-server
host="web-lab-$(uname -m)"
nix flake show --offline
nix eval --offline ".#nixosConfigurations.$host.config.services.nginx.enable"
```

Read `configuration.nix` and its imports. `guest.nix` preserves access and the installed state version; `disk.nix` matches the image's partitions; `web-server.nix` adds nginx and a firewall rule. `root = site` passes a built store directory to a system service.

## 5–15 minutes: activate version one

```sh
sudo nixos-rebuild switch --offline --flake ".#$host"
systemctl status nginx --no-pager
curl --fail http://localhost/
readlink /run/current-system
```

Expected: nginx is active and the response contains `<h1>Hello, Gambiconf!</h1>`. A system generation now refers to the page's immutable store path.

Optional browser access from your host, using the SSH alias in the main README:

```sh
ssh -N -L 8080:127.0.0.1:80 gambiconf
```

Open `http://localhost:8080`. This tunnels through the existing SSH forwarding; QEMU needs no additional port mapping. A localhost request or SSH tunnel does not test the guest's ingress firewall rule.

## 15–22 minutes: change the page

Edit only the title in `site.json` to `Version two` with `nano site.json`, then:

```sh
sudo nixos-rebuild switch --offline --flake ".#$host"
curl --fail http://localhost/
readlink /run/current-system
```

Expected: the new heading and a different system store path. Both specified states are prebuilt, so this exercise needs no downloads. The site recipe normalizes JSON before building: changing whitespace in your editor does not invalidate the prepared version. Other titles or configuration changes can require additional build tools; warm those separately for an extended demo.

## 22–27 minutes: roll back

```sh
sudo nixos-rebuild switch --rollback --flake ".#$host"
curl --fail http://localhost/
readlink /run/current-system
```

Expected: version one's heading and system path return. Keep the two switches adjacent so the previous generation is version one. The flake reference also lets `nixos-rebuild` resolve its own tool from the pin, without falling back to a legacy channel lookup.

## 27–30 minutes: explain what changed

- The system generation selects a page, nginx configuration and service definitions together.
- The site is generated during a build, not at service startup.
- Rollback did **not** undo `site.json` in the workspace or restore arbitrary mutable service data. A subsequent rebuild still uses the edited title.
- `system.stateVersion` is compatibility configuration, not the nixpkgs update mechanism.

Restore the fixture before repeating the exercise. Do not garbage-collect the preloaded workshop paths while using the image. `make run` discards the guest session on exit.

## Troubleshooting

- Missing `nixos-rebuild` or workspace: use the updated training image.
- Missing offline dependency: confirm you kept the supplied lock and use the current image. Updating inputs requires downloading another closure.
- Failed rebuild: inspect `--show-trace -L` output; activation has not necessarily happened. Compare with `systemctl status nginx` and `journalctl -u nginx`.
- Running on macOS: perform the system switch in the guest, not on the host. Building `system.build.vm` on a Linux builder is an optional instructor workflow.

---
Sources:
- <https://nix.dev/tutorials/nixos/nixos-configuration-on-vm.html>
- <https://nixos.org/manual/nixos/stable/#sec-changing-config>
