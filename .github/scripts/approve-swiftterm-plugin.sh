#!/usr/bin/env bash
set -euo pipefail

approved_revision=b30669619244453a66b14a6b10ec859e3016d6fd
lockfile=macSCP.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved

if ! jq -e --arg revision "$approved_revision" \
  'any(.pins[]; .identity == "swiftterm" and .state.revision == $revision)' \
  "$lockfile" > /dev/null; then
  echo "Review the SwiftTerm revision in Package.resolved before updating the approved plugin fingerprint." >&2
  exit 1
fi

security_dir="$HOME/Library/org.swift.swiftpm/security"
mkdir -p "$security_dir"
jq -n --arg revision "$approved_revision" '[
  {
    packageIdentity: "swiftterm",
    targetName: "SwiftTermBuildInfoPlugin",
    fingerprint: $revision
  }
]' > "$security_dir/plugins.json"
