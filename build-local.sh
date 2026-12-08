#!/bin/bash
# ==============================================================================
# macSCP Local Build Script
# Builds macSCP using the 'macSCP (Local)' scheme and 'Local' configuration
# (Ad-hoc signing / Sign to Run Locally - no Apple Developer Team needed).
# ==============================================================================

set -eo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_NAME="macSCP"
APP_BUNDLE="${APP_NAME}.app"
SCHEME="macSCP (Local)"
CONFIGURATION="Local"
OUTPUT_DIR="${PROJECT_DIR}/build"
# Stage Xcode products separately from the app that users launch.
PRODUCTS_ROOT="${OUTPUT_DIR}/.products"
XCODE_PATH="/usr/bin:/bin:/usr/sbin:/sbin"
XCODE_ARGS=(
    -project "${PROJECT_DIR}/macSCP.xcodeproj"
    -scheme "${SCHEME}"
    -configuration "${CONFIGURATION}"
    -skipPackageUpdates
    "SYMROOT=${PRODUCTS_ROOT}"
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

APP_SOURCE="${PRODUCTS_ROOT}/${CONFIGURATION}/${APP_BUNDLE}"

if [ ! -d "${APP_SOURCE}" ]; then
    echo "❌ Build product not found at: ${APP_SOURCE}"
    exit 1
fi

mkdir -p "${OUTPUT_DIR}"
LOCAL_APP="${OUTPUT_DIR}/${APP_BUNDLE}"
rm -rf "${LOCAL_APP}"
cp -R "${APP_SOURCE}" "${OUTPUT_DIR}/"

echo ""
echo "✅ Build succeeded!"
echo "📍 App bundle copied to: ${LOCAL_APP}"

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
