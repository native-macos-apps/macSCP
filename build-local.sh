#!/bin/bash
# ==============================================================================
# macSCP Local Build Script
# Builds macSCP using the 'macSCP' scheme and 'Debug' configuration
# (signed with the configured Apple Development team).
# ==============================================================================

set -eo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
APP_NAME="macSCP"
APP_BUNDLE="${APP_NAME}.app"
SCHEME="macSCP"
CONFIGURATION="Debug"
XCODE_PATH="/usr/bin:/bin:/usr/sbin:/sbin"
XCODE_ARGS=(
    -project "${PROJECT_DIR}/macSCP.xcodeproj"
    -scheme "${SCHEME}"
    -configuration "${CONFIGURATION}"
    -skipPackageUpdates
    -disableAutomaticPackageResolution
    -onlyUsePackageVersionsFromResolvedFile
)

INSTALL=false
OPEN_APP=false

# Parse flags
for arg in "$@"; do
    case "$arg" in
        --install|-i)
            INSTALL=true
            ;;
        --open|-o)
            OPEN_APP=true
            ;;
        --help|-h)
            echo "Usage: ./build-local.sh [options]"
            echo ""
            echo "Options:"
            echo "  --install, -i   Copy built app to /Applications"
            echo "  --open, -o      Open the app immediately after building"
            echo "  --help, -h      Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $arg"
            echo "Run ./build-local.sh --help for options."
            exit 1
            ;;
    esac
done

VERSION="${MACSCP_VERSION:-}"
if [ -z "$VERSION" ]; then
    VERSION=$(git -C "$PROJECT_DIR" describe --tags --abbrev=0 --match 'v*' 2>/dev/null || true)
    VERSION="${VERSION#v}"
fi
if [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    XCODE_ARGS+=("MARKETING_VERSION=${VERSION}")
fi
BUILD_NUMBER="${MACSCP_BUILD_NUMBER:-$(date +%m%d%Y)}"
XCODE_ARGS+=("CURRENT_PROJECT_VERSION=${BUILD_NUMBER}")

echo "🚀 Building ${APP_NAME} locally (Scheme: '${SCHEME}', Config: '${CONFIGURATION}')..."

# Xcode includes PATH and terminal-dependent diagnostics in build signatures.
# Keep the tool paths stable and always give xcodebuild a pipe for output.
BUILD_FORMATTER=cat
if command -v xcpretty >/dev/null 2>&1; then
    BUILD_FORMATTER=xcpretty
fi
PATH="${XCODE_PATH}" /usr/bin/xcodebuild build "${XCODE_ARGS[@]}" 2>&1 | "${BUILD_FORMATTER}"

LOCAL_APP="$("$PROJECT_DIR/scripts/xcode-app-path.sh" "$CONFIGURATION")"

echo ""
echo "✅ Build succeeded!"
echo "📍 App bundle: ${LOCAL_APP}"

if [ "${INSTALL}" = true ]; then
    echo "📦 Installing to /Applications/${APP_BUNDLE}..."
    rm -rf "/Applications/${APP_BUNDLE}"
    cp -R "${LOCAL_APP}" "/Applications/"
    echo "✨ Installed successfully to /Applications/${APP_BUNDLE}"
fi

if [ "${OPEN_APP}" = true ]; then
    TARGET_TO_OPEN="${LOCAL_APP}"
    if [ "${INSTALL}" = true ]; then
        TARGET_TO_OPEN="/Applications/${APP_BUNDLE}"
    fi
    echo "🎉 Launching ${TARGET_TO_OPEN}..."
    open -n "${TARGET_TO_OPEN}"
fi
