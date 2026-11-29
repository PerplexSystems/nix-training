# Advanced Derivation Attributes

> Rarely used attributes that control inputs, check outputs, schedule builds, allow controlled impurity, and, most importantly, choose the **derivation type**.

## Inputs
- **`exportReferencesGraph = [ "name" path … ]`** writes the reference graph of `path` to the file `name` in the build dir. NixOS uses it to build initrds and ISOs that contain a whole closure.
- **`passAsFile = [ "big" ]`** means the builder gets `$bigPath` (a temp file) instead of `$big`. Use it for values too large for the environment.
- **`__structuredAttrs = true`** serializes all attributes to JSON (`.attrs.json`) instead of env vars. There is no size limit, and it enables `outputChecks`. ⚠️ With it enabled, the top-level `allowed*` and `disallowed*` checks are ignored. Put them in `outputChecks` instead.

## Output checks
| Attr | Checks |
|---|---|
| `allowedReferences` | direct runtime deps must be in this list (`[]` = none; `"out"` allows a self-reference) |
| `allowedRequisites` | the same, for the **whole closure** |
| `disallowedReferences` | direct runtime deps must *not* include these |
| `disallowedRequisites` | the closure must *not* include these |

With structured attrs, checks go per output and gain size limits:
```nix
__structuredAttrs = true;
outputChecks.out = {
  maxClosureSize = 256 * 1024 * 1024;
  disallowedRequisites = [ stdenv.cc "dev" ];
};
outputChecks.dev.maxSize = 128 * 1024;
unsafeDiscardReferences.out = true;   # skip reference scanning, e.g. for disk images
```

## Build scheduling
- `preferLocalBuild = true`: don't send it to remote builders, because it's cheap to do locally.
- `allowSubstitutes = false`: always build instead of downloading. `always-allow-substitutes` overrides this.
- `requiredSystemFeatures = [ "kvm" ]`: only build on machines whose `system-features` include these.

## Controlled impurity
- `impureEnvVars = [ "http_proxy" "https_proxy" ]` passes these through from the caller's (or daemon's) environment. It **only works in fixed-output derivations**.

## Derivation types
| Type | Attributes | Store path depends on… |
|---|---|---|
| **Input-addressed** (default) | none | the hash of all *inputs* (the `.drv`) |
| **Fixed-output (FOD)** | `outputHash` + `outputHashAlgo` + `outputHashMode` | the declared *output hash*. Network access is allowed. This is how fetchers work. |
| **Floating CA** *(experimental `ca-derivations`)* | `__contentAddressed = true` + algo + mode, **no** `outputHash` | the actual output content, known after the build |

- `outputHashMode`: `"flat"` (the default, a single file), `"recursive"` / `"nar"` (a tree), and experimental `"text"` and `"git"`.
- `outputHashAlgo`: `"sha256"`, `"sha512"`, `"sha1"`, `"blake3"`, or `null` when `outputHash` is SRI (`"sha256-…="`).
- Convert hash formats with `builtins.convertHash` or `nix hash convert`.

> A store derivation where a cryptographic hash of the output is determined in advance using the `outputHash` attribute, and where the `builder` executable has access to the network.
>
> — [Nix Reference Manual 2.35, Glossary: fixed-output derivation](https://nix.dev/manual/nix/2.35/glossary.html)

In practice you don't write these attributes yourself. Nixpkgs fetchers set them for you, as in the GNU Hello exercise:

```nix
src = fetchurl {
  url = "https://ftp.gnu.org/gnu/hello/hello-${version}.tar.gz";
  sha256 = "1ayhp9v4m4rdhjmnl2bq3cibrbqqkgjbl3s7yk2nhlh8vj3ay16g";
};
```

From `01-gnu-hello/`, `nix derivation show .#hello.src` shows that the source's `out` output carries a fixed `hash` (in SRI form) and `"method": "flat"`. A hand-written fixed-output derivation would still need its downloader (and TLS certificates) from the store; a host `/bin/sh` with `curl` is not a declared builder.

## See also
- [derivations.md](derivations.md)
- [../02-nix-store/store-objects.md](../02-nix-store/store-objects.md): the content-addressing methods

---
Source: <https://nix.dev/manual/nix/2.35/language/advanced-attributes.html>
