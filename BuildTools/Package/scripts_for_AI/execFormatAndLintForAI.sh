#!/bin/sh

# プロジェクトルートから実行する（AIのための）SwiftLint/SwiftFormat実行スクリプト

set -e

# スクリプトの場所を特定
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== Running SwiftFormat ==="
"${SCRIPT_DIR}/execSwiftFormatForAI.sh"

echo ""
echo "=== Running SwiftLint ==="
"${SCRIPT_DIR}/execSwiftLintForAI.sh"