set -euo pipefail

APPEX_NAME="Deflector Widget Extension.appex"

if [[ "${EFFECTIVE_PLATFORM_NAME}" == "-iphonesimulator" ]]; then
  SRC_APPEX="${SRCROOT}/PrebuiltExtensions/DerivedData/iphonesimulator/Build/Products/Debug-iphonesimulator/${APPEX_NAME}"
else
  SRC_APPEX="${SRCROOT}/PrebuiltExtensions/DerivedData/iphoneos/Build/Products/Release-iphoneos/${APPEX_NAME}"
fi

# Check prebuilt appex
if [[ ! -d "$SRC_APPEX" ]]; then
  echo "error: Prebuilt ${APPEX_NAME} not found. Run PrebuiltExtensions/Build.sh with iOS 26 SDK."
  exit 1
fi

DEST_DIR="${BUILT_PRODUCTS_DIR}/${WRAPPER_NAME}/PlugIns"
mkdir -p "$DEST_DIR"

# Delete current and copy
rm -rf "${DEST_DIR}/${APPEX_NAME}"
cp -R "$SRC_APPEX" "$DEST_DIR/"

# Resign
if [[ "${CODE_SIGNING_ALLOWED:-NO}" == "YES" ]]; then
  codesign --force --sign "${EXPANDED_CODE_SIGN_IDENTITY}" \
    --preserve-metadata=identifier,flags \
    --entitlements "${SRCROOT}/WidgetExtension/Deflector Widget Extension.entitlements" \
    "${DEST_DIR}/${APPEX_NAME}"
fi
