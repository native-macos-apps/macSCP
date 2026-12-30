#!/bin/bash

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

team=PVTM39BSFL
for secret in APPLE_DEVELOPER_ID_P12_BASE64 APPLE_DEVELOPER_ID_P12_PASSWORD; do
    if [[ -z "${!secret:-}" ]]; then
        echo "::error::Missing GitHub Actions secret $secret"
        exit 1
    fi
done

work_dir="$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/macscp-notary.XXXXXXXX")"
keychain="$work_dir/release.keychain-db"
trap 'security delete-keychain "$keychain" >/dev/null 2>&1 || true; rm -rf -- "$work_dir"' EXIT

if [[ -n "${APPLE_NOTARY_KEY_BASE64:-}" && -n "${APPLE_NOTARY_KEY_ID:-}" && -n "${APPLE_NOTARY_ISSUER_ID:-}" ]]; then
    printf '%s' "$APPLE_NOTARY_KEY_BASE64" | base64 -D > "$work_dir/notary.p8"
    notary_auth=(--key "$work_dir/notary.p8" --key-id "$APPLE_NOTARY_KEY_ID" --issuer "$APPLE_NOTARY_ISSUER_ID")
elif [[ -n "${APPLE_NOTARY_APPLE_ID:-}" && -n "${APPLE_NOTARY_APP_SPECIFIC_PASSWORD:-}" ]]; then
    notary_auth=(--apple-id "$APPLE_NOTARY_APPLE_ID" --password "$APPLE_NOTARY_APP_SPECIFIC_PASSWORD" --team-id "$team")
else
    echo "::error::Configure the Apple notary account and app-specific password, or all three App Store Connect team key secrets."
    exit 1
fi
xcrun notarytool history "${notary_auth[@]}" --no-progress --output-format json > /dev/null

keychain_password="$(openssl rand -hex 32)"
printf '%s' "$APPLE_DEVELOPER_ID_P12_BASE64" | base64 -D > "$work_dir/certificate.p12"
security create-keychain -p "$keychain_password" "$keychain"
security set-keychain-settings -lut 3600 "$keychain"
security unlock-keychain -p "$keychain_password" "$keychain"
security list-keychains -d user -s "$keychain"
security import "$work_dir/certificate.p12" -k "$keychain" -f pkcs12 \
    -P "$APPLE_DEVELOPER_ID_P12_PASSWORD" -T /usr/bin/codesign
security set-key-partition-list -S apple-tool:,apple: -s -k "$keychain_password" "$keychain"
identity="$(security find-identity -v -p codesigning "$keychain" |
    awk -v team="$team" '/"Developer ID Application: / && index($0, "(" team ")\"") { print $2 }')"
if [[ ! "$identity" =~ ^[A-Fa-f0-9]{40}$ ]]; then
    echo "::error::The .p12 must contain exactly one valid Developer ID Application identity for team $team."
    exit 1
fi
rm -f "$work_dir/certificate.p12"
unset APPLE_DEVELOPER_ID_P12_BASE64 APPLE_DEVELOPER_ID_P12_PASSWORD
unset APPLE_NOTARY_APPLE_ID APPLE_NOTARY_APP_SPECIFIC_PASSWORD APPLE_NOTARY_KEY_BASE64 APPLE_NOTARY_KEY_ID APPLE_NOTARY_ISSUER_ID

MACSCP_SIGNING_IDENTITY="$identity" MACSCP_SIGNING_TEAM="$team" MACSCP_SIGNING_PROFILE= ./scripts/build-dmg.sh
app="$(./scripts/find-app-path.sh Release)"
codesign --verify --strict -R="certificate leaf = H\"$identity\"" "$app"
bundle_id="$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")"
dmg="macSCP-${MACSCP_VERSION:?Set MACSCP_VERSION}.dmg"
codesign --sign "$identity" --keychain "$keychain" --timestamp --identifier "$bundle_id.dmg" "$dmg"

result="$work_dir/notary.json"
if ! xcrun notarytool submit "$dmg" "${notary_auth[@]}" --wait --timeout 30m --output-format json > "$result" ||
    [[ "$(plutil -extract status raw -o - "$result" 2>/dev/null)" != Accepted ]]; then
    cat "$result"
    if submission="$(plutil -extract id raw -o - "$result" 2>/dev/null)"; then
        xcrun notarytool log "$submission" "${notary_auth[@]}" || true
    fi
    echo "::error::Apple notarization did not accept $dmg."
    exit 1
fi

xcrun stapler staple "$dmg"
xcrun stapler validate "$dmg"
codesign --verify --strict --verbose=2 "$dmg"
spctl --assess --type open --context context:primary-signature --verbose=2 "$dmg"
