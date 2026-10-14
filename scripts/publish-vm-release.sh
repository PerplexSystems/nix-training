#!/usr/bin/env bash
set -euo pipefail

command=${1:?Usage: publish-vm-release.sh prepare | upload TAG ARCH IMAGE | publish TAG}
shift
repo=${GH_REPO:-${GITHUB_REPOSITORY:?Set GH_REPO or GITHUB_REPOSITORY}}
sha=${GITHUB_SHA:?Set GITHUB_SHA}

load_release() {
  release=$(gh release view "$tag" --repo "$repo" --json isDraft,targetCommitish,assets)
  if ! jq --exit-status --arg sha "$sha" '.targetCommitish == $sha' <<< "$release" >/dev/null; then
    echo "Release $tag does not target the checked commit $sha." >&2
    exit 1
  fi
}

case "$command" in
  prepare)
    # Compute once and pass via job outputs. A failed-job rerun must reuse the
    # original draft tag even though GITHUB_RUN_ATTEMPT has changed.
    tag="vm-${GITHUB_RUN_ID:?Set GITHUB_RUN_ID}-${GITHUB_RUN_ATTEMPT:?Set GITHUB_RUN_ATTEMPT}"
    : "${GITHUB_OUTPUT:?Set GITHUB_OUTPUT}"
    gh release create "$tag" \
      --repo "$repo" \
      --target "$sha" \
      --title "Nix training QEMU image" \
      --notes "Built and boot-tested from commit $sha. Offline core exercises and web-server switch/rollback checked. Login: gambi / gambi. Nix flakes enabled; workspace: ~/nix-training." \
      --draft
    printf 'tag=%s\n' "$tag" >> "$GITHUB_OUTPUT"
    ;;
  upload)
    tag=${1:?Set release tag}
    arch=${2:?Set image architecture}
    image=${3:?Set checked image path}
    case "$arch" in
      x86_64 | aarch64) ;;
      *) echo "Unsupported image architecture: $arch" >&2; exit 1 ;;
    esac
    if [[ ! -s "$image" || ${image##*/} != "nix-training-$arch.qcow2" ]]; then
      echo "Expected a nonempty nix-training-$arch.qcow2 image." >&2
      exit 1
    fi
    load_release
    if ! jq --exit-status '.isDraft == true' <<< "$release" >/dev/null; then
      echo "Refusing to replace an asset in published release $tag." >&2
      exit 1
    fi
    # Only draft assets may be replaced; this makes failed-job reruns safe.
    gh release upload "$tag" "$image" --repo "$repo" --clobber
    ;;
  publish)
    tag=${1:?Set release tag}
    load_release
    if ! jq --exit-status '
      (.assets | length) == 2
      and ([.assets[].name] | sort) == ["nix-training-aarch64.qcow2", "nix-training-x86_64.qcow2"]
      and all(.assets[]; .state == "uploaded" and .size > 0)
    ' <<< "$release" >/dev/null; then
      echo "Release $tag must contain both complete, nonempty architecture images." >&2
      exit 1
    fi
    if jq --exit-status '.isDraft == true' <<< "$release" >/dev/null; then
      gh release edit "$tag" --repo "$repo" --draft=false --latest
    else
      # A retried finalization may find that its previous request succeeded.
      echo "Release $tag is already published with both checked images."
    fi
    ;;
  *)
    echo "Unknown release command: $command" >&2
    exit 1
    ;;
esac
