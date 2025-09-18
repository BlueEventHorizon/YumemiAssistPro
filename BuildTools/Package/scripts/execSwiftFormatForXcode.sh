#!/bin/sh

# Xcodeから実行するscript

TOOL_NAME="SwiftFormat"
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

BIN=.build/checkouts/SwiftFormat/.build/release/swiftformat

if [ -e "$BIN" ]; then
  echo "ファイル '$BIN' が存在します。"
else
  echo "ファイル '$BIN' が存在しません。"
  xcrun --sdk macosx swift build -c release --package-path .build/checkouts/SwiftFormat --product swiftformat
fi

$BIN $SRCROOT --config $SRCROOT/.swiftformat