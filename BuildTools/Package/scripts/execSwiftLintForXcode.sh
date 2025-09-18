#!/bin/sh

# Xcodeから実行するscript

TOOL_NAME="SwiftLint"
BUILD_DIR="BuildTools/Package"

if [ \"$ENABLE_PREVIEWS\" == \"YES\" ]; then
    echo "Skip ${TOOL_NAME} Run Script"
    exit 0
fi

if [ "$CI" == "TRUE" ]; then
    echo "Skip ${TOOL_NAME} Run Script"
    exit 0
fi

BIN=$BUILD_DIR/.build/release/swiftlint
SDKROOT=(xcrun --sdk macosx --show-sdk-path)

if [ -e "$BIN" ]; then
  echo "ファイル '$BIN' が存在します。"
else
  echo "ファイル '$BIN' が存在しません。"
  swift build -c release --package-path $BUILD_DIR --product swiftlint
fi

$BIN
