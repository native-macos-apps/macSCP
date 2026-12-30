#!/bin/bash
# Resolve the default DerivedData folder for this checkout without a second
# xcodebuild invocation or a guess based on the most recently built app.
set -euo pipefail

project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
project="$project_dir/macSCP.xcodeproj"
configuration="${1:?Expected a build configuration}"
derived_data="$HOME/Library/Developer/Xcode/DerivedData"
matches=()
for info in "$derived_data"/macSCP-*/info.plist; do
    [[ -f "$info" ]] || continue
    workspace="$(/usr/bin/plutil -extract WorkspacePath raw -o - "$info" 2>/dev/null)" || continue
    [[ "$workspace" -ef "$project" ]] || continue
    app="${info%/info.plist}/Build/Products/$configuration/macSCP.app"
    [[ -d "$app" ]] && matches+=("$app")
done

if [[ ${#matches[@]} -ne 1 ]]; then
    echo "Expected one $configuration app for $project in $derived_data, found ${#matches[@]}." >&2
    exit 1
fi
printf '%s\n' "${matches[0]}"
