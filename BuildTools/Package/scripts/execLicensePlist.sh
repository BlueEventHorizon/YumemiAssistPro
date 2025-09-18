#!/bin/sh

# Xcodeから実行するscript

TOOL_NAME="LicensePlist"
BUILD_DIR="BuildTools/Package"

if [ \"$ENABLE_PREVIEWS\" == \"YES\" ]; then
    echo "Skip ${TOOL_NAME} Run Script"
    exit 0
fi

if [ "$CI" == "TRUE" ]; then
    echo "Skip ${TOOL_NAME} Run Script"
    exit 0
fi

cd "${BUILD_DIR}"

BIN=.build/checkouts/LicensePlist/.build/release/license-plist

if [ -e "$BIN" ]; then
  echo "ファイル '$BIN' が存在します。"
else
  echo "ファイル '$BIN' が存在しません。"
  xcrun --sdk macosx swift build -c release --package-path .build/checkouts/LicensePlist --product license-plist
fi

$BIN --xcodeproj-path $PROJECT_FILE_PATH --package-path Package.swift --output-path $SRCROOT/Resources/Settings.bundle