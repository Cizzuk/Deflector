set -e

if [[ "$EFFECTIVE_PLATFORM_NAME" == "-iphonesimulator" ]]; then
  SRC_APPEX="${SRCROOT}/PrebuiltExtensions/DerivedData/iphonesimulator/Build/Products/Debug-iphonesimulator/Deflector Widget Extension.appex"
else
  SRC_APPEX="${SRCROOT}/PrebuiltExtensions/DerivedData/iphoneos/Build/Products/Release-iphoneos/Deflector Widget Extension.appex"
fi

DEST_DIR="${BUILT_PRODUCTS_DIR}/${WRAPPER_NAME}/PlugIns"
mkdir -p "$DEST_DIR"

# Delete current and copy
rm -rf "${DEST_DIR}/Deflector Widget Extension.appex"
cp -R "$SRC_APPEX" "$DEST_DIR/"

# Resign
if [[ "$CODE_SIGNING_ALLOWED" == "YES" ]]; then
  codesign --force --sign "${EXPANDED_CODE_SIGN_IDENTITY}" \
    --preserve-metadata=identifier,flags \
    --entitlements "${SRCROOT}/WidgetExtension/Deflector Widget Extension.entitlements" \
    "${DEST_DIR}/Deflector Widget Extension.appex"
fi
