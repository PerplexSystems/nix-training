# Running a Signed HTTP Binary Cache on NixOS

> Any Nix store can serve binaries. On NixOS: `services.nix-serve` behind an nginx reverse proxy, a signing key pair, and (optionally) Let's Encrypt HTTPS.

## 1. Services (`binary-cache.nix`)
```nix
{ config, ... }: {
  services.nix-serve = {
    enable = true;
    secretKeyFile = "/var/secrets/cache-private-key.pem";
  };
  services.nginx = {                          # nix-serve lacks IPv6/TLS; nginx fronts it
    enable = true;
    recommendedProxySettings = true;
    virtualHosts.cache.locations."/".proxyPass =
      "http://${config.services.nix-serve.bindAddress}:${toString config.services.nix-serve.port}";
  };
  networking.firewall.allowedTCPPorts = [ config.services.nginx.defaultHTTPListenPort ];
}
```
```sh
nixos-rebuild switch --flake .#cache --target-host root@cache   # import binary-cache.nix in this host's modules
```

## 2. Signing keys
```sh
nix-store --generate-binary-cache-key cache.example.com cache-private-key.pem cache-public-key.pem
scp cache-private-key.pem root@cache:/var/secrets/cache-private-key.pem
ssh root@cache systemctl status nix-serve.service
```
Clients trust the cache by adding it to `substituters` and adding the **public** key (`cache.example.com:…`) to `trusted-public-keys`:
```nix
nix.settings = {
  substituters        = [ "http://cache" ];
  trusted-public-keys = [ "cache.example.com:BASE64…=" ];
};
```

## 3. Verify
```sh
curl http://cache/nix-cache-info           # StoreDir / WantMassQuery / Priority
# On the cache host, from the starter exercise with its supplied lock:
path=$(nix build --no-link --print-out-paths)
store_name=${path##*/}
hash=${store_name%%-*}
curl "http://cache/$hash.narinfo" | grep "Sig: "   # must show your key name
```

## 4. Optional HTTPS
```nix
services.nginx.virtualHosts."cache.example.com" = {
  enableACME = true;
  forceSSL = true;
  locations."/".proxyPass = "http://…nix-serve…";
};
security.acme = { acceptTerms = true; certs."cache.example.com".email = "you@example.com"; };
networking.firewall.allowedTCPPorts = [ 80 443 ];
```

## Operating it
- A cache that is also a remote builder serves everything it builds.
- Push paths into it with post-build hooks, or `nix copy --to …`.
- Keep disk usage in check with `nix.gc` (automatic GC) and `nix.optimise` (dedup).

## Alternatives
`nix-serve-ng` (a faster drop-in), S3-compatible stores (AWS S3, Cloudflare R2, Tigris), `attic` (self-hosted, S3-backed), **Cachix** (SaaS), or `ssh://` / `ssh-ng://` stores.

## See also
- [../02-nix-store/substituters.md](../02-nix-store/substituters.md): the client side
- [../02-nix-store/store-types.md](../02-nix-store/store-types.md)
- [remote-deployment.md](remote-deployment.md): how to get the cache host running

---
Source: <https://nix.dev/tutorials/nixos/binary-cache-setup.html>
