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

entitlements="$work_dir/macSCP.entitlements"
plutil -convert xml1 -o "$entitlements" macSCP/macSCP.entitlements
signing_identity="${MACSCP_SIGNING_IDENTITY:--}"
signing_team="${MACSCP_SIGNING_TEAM:-}"
signing_profile="${MACSCP_SIGNING_PROFILE:-}"
inject_base_entitlements=NO
hardened_runtime=NO
code_sign_flags=
if [[ "$signing_identity" != - && -z "$signing_team" ]]; then
    echo "Signing with an Apple certificate requires MACSCP_SIGNING_TEAM." >&2
    exit 1
fi
if [[ -z "$signing_profile" ]]; then
    # Local and Developer ID builds use the login Keychain without an access group.
    plutil -remove keychain-access-groups "$entitlements"
    if [[ "$signing_identity" != - ]]; then
        hardened_runtime=YES
        code_sign_flags=--timestamp
    fi
else
    if [[ "$signing_identity" == - ]]; then
        echo "A provisioning profile requires an Apple signing identity." >&2
        exit 1
    fi
    inject_base_entitlements=YES
fi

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
    CODE_SIGN_IDENTITY="$signing_identity" \
    CODE_SIGN_INJECT_BASE_ENTITLEMENTS="$inject_base_entitlements" \
    CODE_SIGN_STYLE=Manual \
    CODE_SIGNING_ALLOWED=YES \
    MACSCP_RELEASE_ENTITLEMENTS="$entitlements" \
    DEVELOPMENT_TEAM="$signing_team" \
    ENABLE_HARDENED_RUNTIME="$hardened_runtime" \
    ONLY_ACTIVE_ARCH=NO \
    OTHER_CODE_SIGN_FLAGS="$code_sign_flags" \
    MACSCP_RELEASE_PROVISIONING_PROFILE="$signing_profile"

app="$products/Release/macSCP.app"
architectures=" $(lipo -archs "$app/Contents/MacOS/macSCP") "
if [[ "$architectures" != *" arm64 "* || "$architectures" != *" x86_64 "* ]]; then
    echo "The release app must contain both arm64 and x86_64 executables." >&2
    exit 1
fi
if [[ "$hardened_runtime" == YES ]]; then
    # Xcode signs the framework on copy but leaves Sparkle's bundled helpers ad hoc.
    sparkle="$app/Contents/Frameworks/Sparkle.framework"
    for component in \
        "$sparkle/Versions/Current/XPCServices/Installer.xpc" \
        "$sparkle/Versions/Current/XPCServices/Downloader.xpc" \
        "$sparkle/Versions/Current/Autoupdate" \
        "$sparkle/Versions/Current/Updater.app" \
        "$sparkle" \
        "$app"; do
        codesign --force --sign "$signing_identity" --options runtime --timestamp \
            --preserve-metadata=identifier,entitlements "$component"
    done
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
if [[ -z "$signing_profile" ]]; then
    if plutil -type keychain-access-groups "$entitlements" >/dev/null 2>&1; then
        echo "The app claims a Keychain access group that requires a provisioning profile." >&2
        exit 1
    fi
elif [[ "$(plutil -extract 'com\.apple\.developer\.team-identifier' raw "$entitlements")" != "$signing_team" ]]; then
    echo "The signed app is missing the expected Apple Development team entitlement." >&2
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
