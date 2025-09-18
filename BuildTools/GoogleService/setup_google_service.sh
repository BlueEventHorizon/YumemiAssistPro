echo "Copy GoogleSevice-Info.plist"

GOOGLE_INFO_PLIST=GoogleService-Info.plist

cp "${PROJECT_DIR}/Resources/GoogleService/${CONFIGURATION_NAME}/${GOOGLE_INFO_PLIST}" "${BUILT_PRODUCTS_DIR}/${WRAPPER_NAME}/${GOOGLE_INFO_PLIST}"
