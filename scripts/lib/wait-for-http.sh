#!/usr/bin/env bash
# Wait for actual HTTP content, not just a systemd unit's active state.
# Zero timeout performs one bounded probe, useful for immediate assertions.
wait_for_http() {
  local url=$1 expected=$2 timeout=${3:-120}
  if [[ ! "$timeout" =~ ^[0-9]+$ ]]; then
    echo "Invalid HTTP readiness timeout: $timeout" >&2
    return 1
  fi

  local deadline=$((SECONDS + timeout)) remaining request_timeout
  local response='' curl_status=0 attempts=0
  while :; do
    remaining=$((deadline - SECONDS))
    if ((attempts > 0 && remaining <= 0)); then
      break
    fi
    request_timeout=$remaining
    ((request_timeout > 10)) && request_timeout=10
    ((request_timeout < 1)) && request_timeout=1
    attempts=$((attempts + 1))
    if response=$(curl --fail --silent --show-error --noproxy '*' \
      --connect-timeout 5 --max-time "$request_timeout" "$url" 2>&1); then
      curl_status=0
      if [[ "$response" == *"$expected"* ]]; then
        printf '%s\n' "$response"
        return 0
      fi
    else
      curl_status=$?
    fi

    remaining=$((deadline - SECONDS))
    ((remaining <= 0)) && break
    if ((remaining > 2)); then
      sleep 2
    else
      sleep "$remaining"
    fi
  done

  printf 'HTTP readiness failed after %s probe(s) (timeout %ss): %s\nExpected: %s\nLast curl exit status: %s\nLast response/error:\n%s\n' \
    "$attempts" "$timeout" "$url" "$expected" "$curl_status" "${response:0:4096}" >&2
  return 1
}
