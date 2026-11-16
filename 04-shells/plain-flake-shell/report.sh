#!/usr/bin/env bash
set -euo pipefail
jq --exit-status --raw-output '.title, (.topics[] | "- " + .)' site.json
