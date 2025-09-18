#!/bin/sh

# （AIのための）script

set -e  # エラー時に即座に終了

TOOL_NAME="SwiftLint"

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

# バイナリパスを動的に探す（バージョンに依存しない、macOS版を優先）
BIN_PATH=""
# まずmacOS版を探す
for artifact in .build/artifacts/swiftlint/SwiftLintBinary/SwiftLintBinary.artifactbundle/*macos*/bin/swiftlint; do
    if [ -e "$artifact" ]; then
        BIN_PATH="$artifact"
        break
    fi
done

# macOS版が見つからない場合は任意のバイナリを探す（darwin含む）
if [ -z "$BIN_PATH" ]; then
    for artifact in .build/artifacts/swiftlint/SwiftLintBinary/SwiftLintBinary.artifactbundle/*darwin*/bin/swiftlint; do
        if [ -e "$artifact" ]; then
            BIN_PATH="$artifact"
            break
        fi
    done
fi

if [ -n "$BIN_PATH" ] && [ -e "$BIN_PATH" ]; then
  echo "ファイル '$BIN_PATH' が存在します。"
else
  echo "SwiftLintバイナリが存在しません。ビルドします..."
  # Package.swiftがある場所で実行
  swift build -c release --product Package
  
  # 再度バイナリを探す（macOS版を優先）
  for artifact in .build/artifacts/swiftlint/SwiftLintBinary/SwiftLintBinary.artifactbundle/*macos*/bin/swiftlint; do
    if [ -e "$artifact" ]; then
        BIN_PATH="$artifact"
        break
    fi
  done
  
  if [ -z "$BIN_PATH" ]; then
    for artifact in .build/artifacts/swiftlint/SwiftLintBinary/SwiftLintBinary.artifactbundle/*darwin*/bin/swiftlint; do
        if [ -e "$artifact" ]; then
            BIN_PATH="$artifact"
            break
        fi
    done
  fi
  
  if [ -z "$BIN_PATH" ] || [ ! -e "$BIN_PATH" ]; then
    echo "ERROR: SwiftLintバイナリが見つかりません"
    exit 1
  fi
fi

# プロジェクトルートに戻る
cd "${PROJECT_ROOT}" || exit 1

# SwiftLintを実行
echo "Running SwiftLint..."

# .swiftlint.ymlファイルがある場合は使用
if [ -f ".swiftlint.yml" ]; then
    "${BUILD_DIR}/${BIN_PATH}" --config .swiftlint.yml
else
    # ない場合はデフォルト設定で実行
    echo "WARNING: .swiftlint.yml not found. Using default configuration."
    "${BUILD_DIR}/${BIN_PATH}"
fi