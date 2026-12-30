#!/usr/bin/env bash
set -euo pipefail

swiftterm_revision=b30669619244453a66b14a6b10ec859e3016d6fd
smithy_revision=0514e9a1fb09cb7a2300d22937dd779c873dca89
lockfile=macSCP.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved

if ! jq -e --arg revision "$swiftterm_revision" \
  'any(.pins[]; .identity == "swiftterm" and .state.revision == $revision)' \
  "$lockfile" > /dev/null; then
  echo "Review the SwiftTerm revision in Package.resolved before updating the approved plugin fingerprint." >&2
  exit 1
fi

if ! jq -e --arg revision "$smithy_revision" \
  'any(.pins[]; .identity == "smithy-swift" and .state.revision == $revision)' \
  "$lockfile" > /dev/null; then
  echo "Review the smithy-swift revision in Package.resolved before updating the approved plugin fingerprint." >&2
  exit 1
fi

security_dir="$HOME/Library/org.swift.swiftpm/security"
mkdir -p "$security_dir"
jq -n \
  --arg swiftterm_revision "$swiftterm_revision" \
  --arg smithy_revision "$smithy_revision" '[
  {
    packageIdentity: "swiftterm",
    targetName: "SwiftTermBuildInfoPlugin",
    fingerprint: $swiftterm_revision
  },
  {
    packageIdentity: "smithy-swift",
    targetName: "SmithyCodeGeneratorPlugin",
    fingerprint: $smithy_revision
  }
]' > "$security_dir/plugins.json"
