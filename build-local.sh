#!/bin/bash
# ==============================================================================
# macSCP Local Build Script
# Builds macSCP using the 'macSCP (Local)' scheme and 'Local' configuration
# (Ad-hoc signing / Sign to Run Locally - no Apple Developer Team needed).
# ==============================================================================

set -eo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_NAME="macSCP"
SCHEME="macSCP (Local)"
CONFIGURATION="Local"
OUTPUT_DIR="${PROJECT_DIR}/build"
XCODE_PATH="/usr/bin:/bin:/usr/sbin:/sbin"
XCODE_ARGS=(
    -project "${PROJECT_DIR}/macSCP.xcodeproj"
    -scheme "${SCHEME}"
    -configuration "${CONFIGURATION}"
    -skipPackageUpdates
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

# Locate the built product
BUILD_SETTINGS=$(PATH="${XCODE_PATH}" /usr/bin/xcodebuild "${XCODE_ARGS[@]}" -showBuildSettings)
BUILT_PRODUCTS_DIR=$(awk -F' = ' '/^[[:space:]]*BUILT_PRODUCTS_DIR =/ && !found { print $2; found = 1 }' <<< "${BUILD_SETTINGS}")
FULL_PRODUCT_NAME=$(awk -F' = ' '/^[[:space:]]*FULL_PRODUCT_NAME =/ && !found { print $2; found = 1 }' <<< "${BUILD_SETTINGS}")

if [ -z "${FULL_PRODUCT_NAME}" ]; then
    FULL_PRODUCT_NAME="${APP_NAME}.app"
fi

APP_SOURCE="${BUILT_PRODUCTS_DIR}/${FULL_PRODUCT_NAME}"

if [ ! -d "${APP_SOURCE}" ]; then
    echo "❌ Build product not found at: ${APP_SOURCE}"
    exit 1
fi

mkdir -p "${OUTPUT_DIR}"
rm -rf "${OUTPUT_DIR}/${FULL_PRODUCT_NAME}"
cp -R "${APP_SOURCE}" "${OUTPUT_DIR}/"

LOCAL_APP="${OUTPUT_DIR}/${FULL_PRODUCT_NAME}"
echo ""
echo "✅ Build succeeded!"
echo "📍 App bundle copied to: ${LOCAL_APP}"

if [ "${INSTALL}" = true ]; then
    echo "📦 Installing to /Applications/${FULL_PRODUCT_NAME}..."
    rm -rf "/Applications/${FULL_PRODUCT_NAME}"
    cp -R "${LOCAL_APP}" "/Applications/"
    echo "✨ Installed successfully to /Applications/${FULL_PRODUCT_NAME}"
fi

if [ "${OPEN_APP}" = true ]; then
    TARGET_TO_OPEN="${LOCAL_APP}"
    if [ "${INSTALL}" = true ]; then
        TARGET_TO_OPEN="/Applications/${FULL_PRODUCT_NAME}"
    fi
    echo "🎉 Launching ${TARGET_TO_OPEN}..."
    open -n "${TARGET_TO_OPEN}"
fi
