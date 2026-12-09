#!/bin/bash

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

version="${MACSCP_VERSION:-}"
if [ -z "$version" ]; then
    version=$(git describe --tags --abbrev=0 --match 'v*')
    version="${version#v}"
fi
if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Use a three-part numeric MACSCP_VERSION such as 0.2.4." >&2
    exit 1
fi
build_number="${MACSCP_BUILD_NUMBER:-$(date +%Y%m%d%H%M)}"

work_dir=$(mktemp -d "${TMPDIR:-/tmp}/macscp-dmg.XXXXXXXX")
trap 'rm -rf "$work_dir"' EXIT
products="$PWD/build/.products"
package_args=()
if [ -n "${MACSCP_SOURCE_PACKAGES_DIR:-}" ]; then
    package_args=(-clonedSourcePackagesDirPath "$MACSCP_SOURCE_PACKAGES_DIR")
fi

# App Sandbox entitlements work with ad hoc signing. The shared Keychain access
# group requires a provisioning profile, so this build uses the login keychain.
entitlements="$work_dir/macSCP.entitlements"
plutil -convert xml1 -o "$entitlements" macSCP/macSCP.entitlements
plutil -remove keychain-access-groups "$entitlements"

xcodebuild build \
    -project macSCP.xcodeproj \
    -scheme macSCP \
    -configuration Release \
    -destination 'generic/platform=macOS' \
    -onlyUsePackageVersionsFromResolvedFile \
    ${package_args[@]+"${package_args[@]}"} \
    ARCHS="arm64 x86_64" \
    SYMROOT="$products" \
    MARKETING_VERSION="$version" \
    CURRENT_PROJECT_VERSION="$build_number" \
    CODE_SIGN_IDENTITY=- \
    CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO \
    CODE_SIGN_STYLE=Manual \
    CODE_SIGNING_ALLOWED=YES \
    MACSCP_RELEASE_ENTITLEMENTS="$entitlements" \
    DEVELOPMENT_TEAM= \
    ONLY_ACTIVE_ARCH=NO \
    PROVISIONING_PROFILE_SPECIFIER=

app="$products/Release/macSCP.app"
architectures=" $(lipo -archs "$app/Contents/MacOS/macSCP") "
if [[ "$architectures" != *" arm64 "* || "$architectures" != *" x86_64 "* ]]; then
    echo "The release app must contain both arm64 and x86_64 executables." >&2
    exit 1
fi
codesign --verify --deep --strict --verbose=2 "$app"
codesign -d --xml --entitlements - "$app" > "$entitlements"
for key in \
    'com\.apple\.security\.app-sandbox' \
    'com\.apple\.security\.files\.user-selected\.read-write' \
    'com\.apple\.security\.files\.bookmarks\.app-scope'; do
    if [ "$(plutil -extract "$key" raw -expect bool "$entitlements")" != true ]; then
        echo "Missing or disabled entitlement: ${key//\\/}" >&2
        exit 1
    fi
done
if plutil -type keychain-access-groups "$entitlements" >/dev/null 2>&1; then
    echo "The app claims a Keychain access group that requires a provisioning profile." >&2
    exit 1
fi

staging="$work_dir/staging"
mkdir "$staging"
ditto "$app" "$staging/macSCP.app"
ln -s /Applications "$staging/Applications"

dmg="macSCP-$version.dmg"
hdiutil create -volname macSCP -srcfolder "$staging" -format UDZO "$work_dir/$dmg"
mv -f "$work_dir/$dmg" "$dmg"
echo "Created $dmg"
