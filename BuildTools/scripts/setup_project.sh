#!/bin/bash

# setup_project_config.sh
# プロジェクト設定の対話型セットアップスクリプト
# GitHub URLと開発チーム設定を変更します

set -e

# カラー出力の設定
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ファイルパスの設定
GITHUB_RULE_FILE="docs/rules/github_rule.md"
XCCONFIG_FILE="Resources/XCConfig/Common.xcconfig"
SWIFT_VERSION_FILE=".swift-version"
PACKAGE_SWIFT_FILE="BuildTools/Package/Package.swift"

# プロジェクトルートディレクトリに移動
cd "$(dirname "$0")/../.."

# 現在値取得関数群
get_current_github_owner() {
    # ghコマンドが利用可能な場合は、現在のリポジトリから取得
    if command -v gh >/dev/null 2>&1 && gh repo view >/dev/null 2>&1; then
        gh repo view --json owner --jq '.owner.login' 2>/dev/null
    elif [ -f "$GITHUB_RULE_FILE" ]; then
        # ghコマンドが使えない場合は、github_rule.mdから取得
        grep "^- オーナー:" "$GITHUB_RULE_FILE" | cut -d':' -f2 | sed 's/^ *//g'
    fi
}

get_current_github_repo() {
    # ghコマンドが利用可能な場合は、現在のリポジトリから取得
    if command -v gh >/dev/null 2>&1 && gh repo view >/dev/null 2>&1; then
        gh repo view --json name --jq '.name' 2>/dev/null
    elif [ -f "$GITHUB_RULE_FILE" ]; then
        # ghコマンドが使えない場合は、github_rule.mdから取得
        grep "^- リポジトリ:" "$GITHUB_RULE_FILE" | cut -d':' -f2 | sed 's/^ *//g'
    fi
}

get_current_github_reviewer() {
    if [ -f "$GITHUB_RULE_FILE" ]; then
        grep "^- レビューア:" "$GITHUB_RULE_FILE" | cut -d':' -f2 | sed 's/^ *//g'
    fi
}

get_current_release_team() {
    if [ -f "$XCCONFIG_FILE" ]; then
        grep "RELEASE_DEVELOPMENT_TEAM" "$XCCONFIG_FILE" | cut -d'=' -f2 | awk '{print $1}'
    fi
}

get_current_debug_team() {
    if [ -f "$XCCONFIG_FILE" ]; then
        grep "DEBUG_DEVELOPMENT_TEAM" "$XCCONFIG_FILE" | cut -d'=' -f2 | awk '{print $1}'
    fi
}

get_current_ios_version() {
    if [ -f "$XCCONFIG_FILE" ]; then
        grep "IPHONEOS_DEPLOYMENT_TARGET" "$XCCONFIG_FILE" | cut -d'=' -f2
    fi
}

get_current_swift_version() {
    if [ -f "$XCCONFIG_FILE" ]; then
        grep "SWIFT_VERSION" "$XCCONFIG_FILE" | cut -d'=' -f2
    fi
}

get_current_app_name() {
    if [ -f "$XCCONFIG_FILE" ]; then
        grep "^APP_NAME=" "$XCCONFIG_FILE" | cut -d'=' -f2
    fi
}

get_current_release_company_id() {
    if [ -f "$XCCONFIG_FILE" ]; then
        grep "COMPANY_IDENTIFIER_FOR_RELEASE" "$XCCONFIG_FILE" | cut -d'=' -f2
    fi
}

get_current_debug_company_id() {
    if [ -f "$XCCONFIG_FILE" ]; then
        grep "COMPANY_IDENTIFIER_FOR_DEBUG" "$XCCONFIG_FILE" | cut -d'=' -f2
    fi
}

get_current_bundle_name() {
    if [ -f "$XCCONFIG_FILE" ]; then
        grep "^BUNDLE_NAME=" "$XCCONFIG_FILE" | cut -d'=' -f2
    fi
}

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   プロジェクト設定セットアップ${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# 現在の設定を表示
echo -e "${YELLOW}現在の設定:${NC}"

if [ -f "$GITHUB_RULE_FILE" ]; then
    echo -e "${BLUE}GitHub設定:${NC}"
    if command -v gh >/dev/null 2>&1 && gh repo view >/dev/null 2>&1; then
        echo -e "${GREEN}  ✓ ghコマンド利用可能 - 現在のリポジトリから設定を自動取得${NC}"
    else
        echo -e "${YELLOW}  ⚠ ghコマンド未利用 - github_rule.mdから設定を取得${NC}"
    fi
    grep -E "^- オーナー:|^- リポジトリ:|^- レビューア:" "$GITHUB_RULE_FILE" || echo "設定なし"
    echo ""
else
    echo -e "${RED}エラー: $GITHUB_RULE_FILE が見つかりません${NC}"
    exit 1
fi

if [ -f "$XCCONFIG_FILE" ]; then
    echo -e "${BLUE}開発チーム設定:${NC}"
    grep -E "(RELEASE_DEVELOPMENT_TEAM|DEBUG_DEVELOPMENT_TEAM)" "$XCCONFIG_FILE" || echo "設定なし"
    echo ""
    echo -e "${BLUE}iOSターゲットバージョン:${NC}"
    grep "IPHONEOS_DEPLOYMENT_TARGET" "$XCCONFIG_FILE" || echo "設定なし"
    echo ""
    echo -e "${BLUE}Swiftバージョン設定:${NC}"
    grep "SWIFT_VERSION" "$XCCONFIG_FILE" || echo "設定なし"
    if [ -f "$SWIFT_VERSION_FILE" ]; then
        echo "  .swift-version: $(cat "$SWIFT_VERSION_FILE")"
    fi
    if [ -f "$PACKAGE_SWIFT_FILE" ]; then
        echo "  Package.swift: $(head -1 "$PACKAGE_SWIFT_FILE")"
    fi
    echo ""
    echo -e "${BLUE}アプリ名設定:${NC}"
    grep "APP_NAME" "$XCCONFIG_FILE" || echo "設定なし"
    echo ""
    echo -e "${BLUE}Bundle Identifierの会社ID設定:${NC}"
    grep -E "(COMPANY_IDENTIFIER_FOR_RELEASE|COMPANY_IDENTIFIER_FOR_DEBUG)" "$XCCONFIG_FILE" || echo "設定なし"
    echo ""
    echo -e "${BLUE}Bundle Name設定:${NC}"
    grep "BUNDLE_NAME" "$XCCONFIG_FILE" || echo "設定なし"
    echo ""
else
    echo -e "${RED}エラー: $XCCONFIG_FILE が見つかりません${NC}"
    exit 1
fi

# 現在値を取得
current_github_owner=$(get_current_github_owner)
current_github_repo=$(get_current_github_repo)
current_github_reviewer=$(get_current_github_reviewer)
current_release_team=$(get_current_release_team)
current_debug_team=$(get_current_debug_team)
current_ios_version=$(get_current_ios_version)
current_swift_version=$(get_current_swift_version)
current_app_name=$(get_current_app_name)
current_release_company_id=$(get_current_release_company_id)
current_debug_company_id=$(get_current_debug_company_id)
current_bundle_name=$(get_current_bundle_name)

# GitHub設定の変更
echo -e "${GREEN}=== GitHub設定 ===${NC}"
if command -v gh >/dev/null 2>&1 && gh repo view >/dev/null 2>&1; then
    echo -e "${GREEN}ghコマンドから現在のリポジトリ情報を自動取得しています...${NC}"
else
    echo -e "${YELLOW}ghコマンドが利用できません。github_rule.mdから情報を取得します。${NC}"
fi
echo "GitHubリポジトリ情報を入力してください（空の場合は現在値を維持）:"
echo ""

read -p "GitHubオーナー名 [$current_github_owner]: " github_owner
read -p "リポジトリ名 [$current_github_repo]: " github_repo
read -p "レビューア (空の場合は未設定) [$current_github_reviewer]: " github_reviewer

# 未入力時はデフォルト値を採用
github_owner=${github_owner:-$current_github_owner}
github_repo=${github_repo:-$current_github_repo}
github_reviewer=${github_reviewer:-$current_github_reviewer}

# 入力値の検証
if [ -z "$github_owner" ] || [ -z "$github_repo" ]; then
    echo -e "${RED}エラー: GitHubオーナー名とリポジトリ名が設定されていません${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}=== 開発チーム設定 ===${NC}"
echo "Apple Developer Team IDを入力してください（空の場合は現在値を維持）:"
echo "(Team IDは Apple Developer ポータルで確認できます)"
echo ""

read -p "リリース用 Development Team ID [$current_release_team]: " release_team_id
read -p "デバッグ用 Development Team ID [$current_debug_team]: " debug_team_id

# 未入力時はデフォルト値を採用
release_team_id=${release_team_id:-$current_release_team}
debug_team_id=${debug_team_id:-$current_debug_team}

# デバッグ用が空の場合はリリース用と同じにする
if [ -z "$debug_team_id" ]; then
    debug_team_id="$release_team_id"
fi

# 入力値の検証
if [ -z "$release_team_id" ]; then
    echo -e "${RED}エラー: リリース用 Development Team ID が設定されていません${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}=== iOSターゲットバージョン設定 ===${NC}"
echo "iOSターゲットバージョンを入力してください（空の場合は現在値を維持）:"
echo ""

read -p "iOSターゲットバージョン [$current_ios_version]: " ios_target_version

# 未入力時はデフォルト値を採用
ios_target_version=${ios_target_version:-$current_ios_version}

# 入力値の検証
if [ -z "$ios_target_version" ]; then
    echo -e "${RED}エラー: iOSターゲットバージョンが設定されていません${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}=== Swiftバージョン設定 ===${NC}"
echo "Swiftバージョンを入力してください（空の場合は現在値を維持）:"
echo ""

read -p "Swiftバージョン [$current_swift_version]: " swift_version

# 未入力時はデフォルト値を採用
swift_version=${swift_version:-$current_swift_version}

# 入力値の検証
if [ -z "$swift_version" ]; then
    echo -e "${RED}エラー: Swiftバージョンが設定されていません${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}=== アプリ名設定 ===${NC}"
echo "アプリ名（表示名）を入力してください（空の場合は現在値を維持）:"
echo ""

read -p "アプリ名 [$current_app_name]: " app_name

# 未入力時はデフォルト値を採用
app_name=${app_name:-$current_app_name}

# 入力値の検証
if [ -z "$app_name" ]; then
    echo -e "${RED}エラー: アプリ名が設定されていません${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}=== Bundle Identifierの会社ID設定 ===${NC}"
echo "Bundle Identifierに使用する会社IDを入力してください（空の場合は現在値を維持）:"
echo "(例: com.example)"
echo ""

read -p "リリース用 Bundle Identifier会社ID [$current_release_company_id]: " release_company_id
read -p "デバッグ用 Bundle Identifier会社ID [$current_debug_company_id]: " debug_company_id

# 未入力時はデフォルト値を採用
release_company_id=${release_company_id:-$current_release_company_id}
debug_company_id=${debug_company_id:-$current_debug_company_id}

# デバッグ用が空の場合はリリース用と同じにする
if [ -z "$debug_company_id" ]; then
    debug_company_id="$release_company_id"
fi

# 入力値の検証
if [ -z "$release_company_id" ]; then
    echo -e "${RED}エラー: リリース用 Bundle Identifier会社ID が設定されていません${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}=== Bundle Name設定 ===${NC}"
echo "Bundle Name（内部名）を入力してください（空の場合は現在値を維持）:"
echo ""

read -p "Bundle Name [$current_bundle_name]: " bundle_name

# 未入力時はデフォルト値を採用
bundle_name=${bundle_name:-$current_bundle_name}

# 入力値の検証
if [ -z "$bundle_name" ]; then
    echo -e "${RED}エラー: Bundle Name が設定されていません${NC}"
    exit 1
fi

# 確認画面
echo ""
echo -e "${YELLOW}=== 設定確認 ===${NC}"
echo "以下の設定で更新します:"
echo ""
# GitHub設定の変更確認
echo -e "${BLUE}GitHub設定:${NC}"
if [ "$github_owner" != "$current_github_owner" ]; then
    echo "  オーナー: $current_github_owner → $github_owner"
else
    echo "  オーナー: $github_owner (変更なし)"
fi
if [ "$github_repo" != "$current_github_repo" ]; then
    echo "  リポジトリ: $current_github_repo → $github_repo"
else
    echo "  リポジトリ: $github_repo (変更なし)"
fi
if [ "$github_reviewer" != "$current_github_reviewer" ]; then
    echo "  レビューア: $current_github_reviewer → $github_reviewer"
else
    if [ -n "$github_reviewer" ]; then
        echo "  レビューア: $github_reviewer (変更なし)"
    else
        echo "  レビューア: 未設定 (変更なし)"
    fi
fi
echo "  Issue URL: https://github.com/$github_owner/$github_repo/issues"
echo "  リポジトリURL: https://github.com/$github_owner/$github_repo"
echo ""

# 開発チーム設定の変更確認
echo -e "${BLUE}開発チーム設定:${NC}"
if [ "$release_team_id" != "$current_release_team" ]; then
    echo "  リリース用 Team ID: $current_release_team → $release_team_id"
else
    echo "  リリース用 Team ID: $release_team_id (変更なし)"
fi
if [ "$debug_team_id" != "$current_debug_team" ]; then
    echo "  デバッグ用 Team ID: $current_debug_team → $debug_team_id"
else
    echo "  デバッグ用 Team ID: $debug_team_id (変更なし)"
fi
echo ""

# iOSターゲットバージョンの変更確認
echo -e "${BLUE}iOSターゲットバージョン:${NC}"
if [ "$ios_target_version" != "$current_ios_version" ]; then
    echo "  iOS Target Version: $current_ios_version → $ios_target_version"
else
    echo "  iOS Target Version: $ios_target_version (変更なし)"
fi
echo ""

# Swiftバージョンの変更確認
echo -e "${BLUE}Swiftバージョン:${NC}"
if [ "$swift_version" != "$current_swift_version" ]; then
    echo "  Swift Version: $current_swift_version → $swift_version"
else
    echo "  Swift Version: $swift_version (変更なし)"
fi
echo ""

# アプリ名の変更確認
echo -e "${BLUE}アプリ名:${NC}"
if [ "$app_name" != "$current_app_name" ]; then
    echo "  App Name: $current_app_name → $app_name"
else
    echo "  App Name: $app_name (変更なし)"
fi
echo ""

# Bundle Identifierの会社ID設定の変更確認
echo -e "${BLUE}Bundle Identifierの会社ID:${NC}"
if [ "$release_company_id" != "$current_release_company_id" ]; then
    echo "  リリース用会社ID: $current_release_company_id → $release_company_id"
else
    echo "  リリース用会社ID: $release_company_id (変更なし)"
fi
if [ "$debug_company_id" != "$current_debug_company_id" ]; then
    echo "  デバッグ用会社ID: $current_debug_company_id → $debug_company_id"
else
    echo "  デバッグ用会社ID: $debug_company_id (変更なし)"
fi
echo ""

# Bundle Nameの変更確認
echo -e "${BLUE}Bundle Name:${NC}"
if [ "$bundle_name" != "$current_bundle_name" ]; then
    echo "  Bundle Name: $current_bundle_name → $bundle_name"
else
    echo "  Bundle Name: $bundle_name (変更なし)"
fi
echo ""

read -p "この設定で更新しますか？ (y/N): " confirm

if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}キャンセルしました${NC}"
    exit 0
fi

# バックアップの作成
echo ""
echo -e "${BLUE}バックアップを作成中...${NC}"
cp "$GITHUB_RULE_FILE" "${GITHUB_RULE_FILE}.backup.$(date +%Y%m%d_%H%M%S)"
cp "$XCCONFIG_FILE" "${XCCONFIG_FILE}.backup.$(date +%Y%m%d_%H%M%S)"
cp "$SWIFT_VERSION_FILE" "${SWIFT_VERSION_FILE}.backup.$(date +%Y%m%d_%H%M%S)"
cp "$PACKAGE_SWIFT_FILE" "${PACKAGE_SWIFT_FILE}.backup.$(date +%Y%m%d_%H%M%S)"

# GitHub設定の更新
echo -e "${BLUE}GitHub設定を更新中...${NC}"

# github_rule.mdの内容を生成
cat > "$GITHUB_RULE_FILE" << EOF
# 本プロジェクトは、下記のGitHubにて管理されています。

GitHub PRなどを作成する時は、こちらの情報を参照してください。

- オーナー: $github_owner
- リポジトリ: $github_repo
- レビューア: $github_reviewer

GitHub URL: https://github.com/$github_owner/$github_repo
GitHub Issue URL: https://github.com/$github_owner/$github_repo/issues
EOF

# XCConfig設定の更新
echo -e "${BLUE}開発チーム設定を更新中...${NC}"

# RELEASE_DEVELOPMENT_TEAMの更新
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS (BSD sed)
    sed -i '' "s/^RELEASE_DEVELOPMENT_TEAM = .*/RELEASE_DEVELOPMENT_TEAM = $release_team_id/" "$XCCONFIG_FILE"
    sed -i '' "s/^DEBUG_DEVELOPMENT_TEAM = .*/DEBUG_DEVELOPMENT_TEAM = $debug_team_id/" "$XCCONFIG_FILE"
    sed -i '' "s/^IPHONEOS_DEPLOYMENT_TARGET=.*/IPHONEOS_DEPLOYMENT_TARGET=$ios_target_version/" "$XCCONFIG_FILE"
    sed -i '' "s/^SWIFT_VERSION=.*/SWIFT_VERSION=$swift_version/" "$XCCONFIG_FILE"
    sed -i '' "s/^APP_NAME=.*/APP_NAME=$app_name/" "$XCCONFIG_FILE"
    sed -i '' "s/^COMPANY_IDENTIFIER_FOR_RELEASE=.*/COMPANY_IDENTIFIER_FOR_RELEASE=$release_company_id/" "$XCCONFIG_FILE"
    sed -i '' "s/^COMPANY_IDENTIFIER_FOR_DEBUG=.*/COMPANY_IDENTIFIER_FOR_DEBUG=$debug_company_id/" "$XCCONFIG_FILE"
    sed -i '' "s/^BUNDLE_NAME=.*/BUNDLE_NAME=$bundle_name/" "$XCCONFIG_FILE"
else
    # Linux (GNU sed)
    sed -i "s/^RELEASE_DEVELOPMENT_TEAM = .*/RELEASE_DEVELOPMENT_TEAM = $release_team_id/" "$XCCONFIG_FILE"
    sed -i "s/^DEBUG_DEVELOPMENT_TEAM = .*/DEBUG_DEVELOPMENT_TEAM = $debug_team_id/" "$XCCONFIG_FILE"
    sed -i "s/^IPHONEOS_DEPLOYMENT_TARGET=.*/IPHONEOS_DEPLOYMENT_TARGET=$ios_target_version/" "$XCCONFIG_FILE"
    sed -i "s/^SWIFT_VERSION=.*/SWIFT_VERSION=$swift_version/" "$XCCONFIG_FILE"
    sed -i "s/^APP_NAME=.*/APP_NAME=$app_name/" "$XCCONFIG_FILE"
    sed -i "s/^COMPANY_IDENTIFIER_FOR_RELEASE=.*/COMPANY_IDENTIFIER_FOR_RELEASE=$release_company_id/" "$XCCONFIG_FILE"
    sed -i "s/^COMPANY_IDENTIFIER_FOR_DEBUG=.*/COMPANY_IDENTIFIER_FOR_DEBUG=$debug_company_id/" "$XCCONFIG_FILE"
    sed -i "s/^BUNDLE_NAME=.*/BUNDLE_NAME=$bundle_name/" "$XCCONFIG_FILE"
fi

# .swift-versionファイルの更新
echo -e "${BLUE}Swift version ファイルを更新中...${NC}"
echo "$swift_version" > "$SWIFT_VERSION_FILE"

# Package.swiftのswift-tools-versionを更新
echo -e "${BLUE}Package.swift swift-tools-version を更新中...${NC}"
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS (BSD sed)
    sed -i '' "s/^\/\/ swift-tools-version: .*/\/\/ swift-tools-version: $swift_version/" "$PACKAGE_SWIFT_FILE"
else
    # Linux (GNU sed)
    sed -i "s/^\/\/ swift-tools-version: .*/\/\/ swift-tools-version: $swift_version/" "$PACKAGE_SWIFT_FILE"
fi

# 結果の確認
echo ""
echo -e "${GREEN}=== 更新完了 ===${NC}"
echo ""
echo -e "${BLUE}更新されたGitHub設定:${NC}"
cat "$GITHUB_RULE_FILE"
echo ""
echo -e "${BLUE}更新された開発チーム設定:${NC}"
grep -E "(RELEASE_DEVELOPMENT_TEAM|DEBUG_DEVELOPMENT_TEAM)" "$XCCONFIG_FILE"
echo ""
echo -e "${BLUE}更新されたiOSターゲットバージョン:${NC}"
grep "IPHONEOS_DEPLOYMENT_TARGET" "$XCCONFIG_FILE"
echo ""
echo -e "${BLUE}更新されたSwiftバージョン設定:${NC}"
grep "SWIFT_VERSION" "$XCCONFIG_FILE"
echo "  .swift-version: $(cat "$SWIFT_VERSION_FILE")"
echo "  Package.swift: $(head -1 "$PACKAGE_SWIFT_FILE")"
echo ""
echo -e "${BLUE}更新されたアプリ名:${NC}"
grep "APP_NAME" "$XCCONFIG_FILE"
echo ""
echo -e "${BLUE}更新されたBundle Identifierの会社ID:${NC}"
grep -E "(COMPANY_IDENTIFIER_FOR_RELEASE|COMPANY_IDENTIFIER_FOR_DEBUG)" "$XCCONFIG_FILE"
echo ""
echo -e "${BLUE}更新されたBundle Name:${NC}"
grep "BUNDLE_NAME" "$XCCONFIG_FILE"
echo ""

echo -e "${GREEN}✅ プロジェクト設定の更新が完了しました！${NC}"
echo -e "${YELLOW}💡 バックアップファイルは以下に保存されています:${NC}"
echo "   - ${GITHUB_RULE_FILE}.backup.*"
echo "   - ${XCCONFIG_FILE}.backup.*"
echo "   - ${SWIFT_VERSION_FILE}.backup.*"
echo "   - ${PACKAGE_SWIFT_FILE}.backup.*"
echo ""
echo -e "${YELLOW}📝 次のステップ:${NC}"
echo "   1. Xcodeでプロジェクトを開き、設定が正しく反映されていることを確認"
echo "   2. 必要に応じてBundle IDやアプリ名も更新"
echo "   3. 変更をGitにコミット"
echo ""
