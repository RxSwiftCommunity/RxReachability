#!/usr/bin/env bash
# Prints the UDID of an available simulator on the newest installed runtime.
#
# Usage: pick-simulator.sh <platform> [device-name-prefix]
#   pick-simulator.sh iOS iPhone
#   pick-simulator.sh tvOS "Apple TV"
#
# Device names change with every Xcode release, so CI resolves one at run time
# instead of hard-coding "iPhone NN".
set -euo pipefail

platform="${1:?usage: pick-simulator.sh <platform> [device-name-prefix]}"
prefix="${2:-}"

udid="$(xcrun simctl list devices available --json | jq -r \
  --arg platform "$platform" --arg prefix "$prefix" '
  [ .devices | to_entries[]
    | select(.key | test("SimRuntime\\." + $platform + "-[0-9-]+$"))
    | { version: (.key | split(".") | last | split("-")[1:] | map(tonumber)),
        devices: [ .value[] | select(.name | startswith($prefix)) ] }
    | select(.devices | length > 0) ]
  | sort_by(.version) | last | .devices[0].udid // empty')"

if [ -z "$udid" ]; then
  echo "No available $platform simulator found (name prefix: '$prefix')" >&2
  exit 1
fi

echo "$udid"
