#!/bin/sh

# （AIのための）script

set -e  # エラー時に即座に終了

TOOL_NAME="SwiftFormat"

# スクリプトの場所からプロジェクトルートを特定
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/../../.." && pwd)"
BUILD_DIR="${PROJECT_ROOT}/BuildTools/Package"

if [ "$ENABLE_PREVIEWS" == "YES" ]; then
    echo "Skip ${TOOL_NAME} Run Script"
    exit 0
fi

if [ "$CI" == "TRUE" ]; then
    echo "Skip ${TOOL_NAME} Run Script"
    exit 0
fi

# BuildTools/Packageディレクトリに移動
cd "${BUILD_DIR}" || exit 1

# バイナリパスを動的に探す
BIN_PATH=".build/checkouts/SwiftFormat/.build/arm64-apple-macosx/release/swiftformat"

# arm64がない場合はx86_64を試す
if [ ! -e "$BIN_PATH" ]; then
    BIN_PATH=".build/checkouts/SwiftFormat/.build/x86_64-apple-macosx/release/swiftformat"
fi

if [ -e "$BIN_PATH" ]; then
  echo "ファイル '$BIN_PATH' が存在します。"
else
  echo "ファイル '$BIN_PATH' が存在しません。ビルドします..."
  # Package.swiftがある場所で実行
  swift build -c release --product Package
  
  # 再度バイナリを探す
  if [ ! -e "$BIN_PATH" ]; then
    BIN_PATH=".build/checkouts/SwiftFormat/.build/x86_64-apple-macosx/release/swiftformat"
  fi
  
  if [ ! -e "$BIN_PATH" ]; then
    echo "ERROR: SwiftFormatバイナリが見つかりません"
    exit 1
  fi
fi

# プロジェクトルートに戻る
cd "${PROJECT_ROOT}" || exit 1

# SwiftFormatを実行
echo "Running SwiftFormat..."
"${BUILD_DIR}/${BIN_PATH}" . --config .swiftformat