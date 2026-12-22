#!/usr/bin/env bash
set -euo pipefail

mode=$1
profile_dir=$(dirname "$2")
bin_dir=$(dirname "$profile_dir")

# SwiftPM can produce a test bundle per target or a single package test bundle.
binaries=()
for bundle in "$bin_dir"/*Tests.xctest; do
    executable="$bundle/Contents/MacOS/$(basename "$bundle" .xctest)"
    if [[ -f "$executable" ]]; then
        binaries+=("$executable")
    fi
done
if [[ -z "${binaries[0]-}" ]]; then
    echo "No SwiftPM test executables found in $bin_dir" >&2
    exit 1
fi

objects=("${binaries[0]}")
for executable in "${binaries[@]:1}"; do
    objects+=(-object "$executable")
done

case "$mode" in
    export) ;;
    show) objects+=(-show-regions -show-line-counts Sources/RxReachability/*.swift Sources/CombineReachability/*.swift) ;;
    *) echo "Usage: $0 {export|show} <swiftpm-codecov-json-path>" >&2; exit 2 ;;
esac
xcrun llvm-cov "$mode" "${objects[@]}" -instr-profile "$profile_dir/default.profdata"
