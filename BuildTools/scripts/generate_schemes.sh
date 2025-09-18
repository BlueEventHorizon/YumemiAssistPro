#!/bin/bash

# Schemeファイル作成スクリプト
# 現在のプロジェクト名を検出して、Dev/Stg/Prod用のSchemeファイルを作成します

# 色付き出力用の関数
print_success() {
    echo -e "\033[0;32m✓ $1\033[0m"
}

print_error() {
    echo -e "\033[0;31m✗ $1\033[0m"
}

print_info() {
    echo -e "\033[0;34mℹ $1\033[0m"
}

# プロジェクトディレクトリ
PROJECT_DIR="."

# .xcodeprojディレクトリを検索してプロジェクト名を取得
PROJECT_NAME=""
for xcodeproj in "$PROJECT_DIR"/*.xcodeproj; do
    if [ -d "$xcodeproj" ]; then
        PROJECT_NAME=$(basename "$xcodeproj" .xcodeproj)
        break
    fi
done

if [ -z "$PROJECT_NAME" ]; then
    print_error "エラー: .xcodeprojディレクトリが見つかりません"
    exit 1
fi

print_info "検出されたプロジェクト名: $PROJECT_NAME"

XCODEPROJ_DIR="$PROJECT_DIR/$PROJECT_NAME.xcodeproj"
SCHEMES_DIR="$XCODEPROJ_DIR/xcshareddata/xcschemes"

# 既存のSchemeファイルを検索
OLD_SCHEME_NAME=""
for scheme in "$SCHEMES_DIR"/*.xcscheme; do
    if [ -f "$scheme" ]; then
        OLD_SCHEME_NAME=$(basename "$scheme")
        break
    fi
done

if [ -z "$OLD_SCHEME_NAME" ]; then
    print_error "エラー: $SCHEMES_DIR にSchemeファイルが見つかりません"
    exit 1
fi

NEW_SCHEME_NAME="$PROJECT_NAME.xcscheme"

# 既に正しい名前の場合はスキップ
if [ "$OLD_SCHEME_NAME" = "$NEW_SCHEME_NAME" ]; then
    print_success "Schemeファイルは既に正しい名前です: $NEW_SCHEME_NAME"
    exit 0
fi

print_info "Schemeファイルの作成を開始します..."

# ベースのSchemeファイルの名前を変更（必要な場合）
if [ "$OLD_SCHEME_NAME" != "$NEW_SCHEME_NAME" ]; then
    mv "$SCHEMES_DIR/$OLD_SCHEME_NAME" "$SCHEMES_DIR/$NEW_SCHEME_NAME"
    if [ $? -eq 0 ]; then
        print_success "ベースSchemeファイルをリネームしました: $OLD_SCHEME_NAME → $NEW_SCHEME_NAME"
    else
        print_error "ベースSchemeファイルのリネームに失敗しました"
        exit 1
    fi
fi

# ==================================================================

# まず、ベースのDev schemeのProfileとArchiveの設定を修正
print_info "Dev用Schemeの設定を修正中..."
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS (BSD sed)
    # ProfileActionとArchiveActionのRelease-ProdをRelease-Devに変更
    sed -i '' '/<ProfileAction/,/<\/ProfileAction>/s/Release-Prod/Release-Dev/g' "$SCHEMES_DIR/$NEW_SCHEME_NAME"
    sed -i '' '/<ArchiveAction/,/<\/ArchiveAction>/s/Release-Prod/Release-Dev/g' "$SCHEMES_DIR/$NEW_SCHEME_NAME"
else
    # Linux (GNU sed)
    sed -i '/<ProfileAction/,/<\/ProfileAction>/s/Release-Prod/Release-Dev/g' "$SCHEMES_DIR/$NEW_SCHEME_NAME"
    sed -i '/<ArchiveAction/,/<\/ArchiveAction>/s/Release-Prod/Release-Dev/g' "$SCHEMES_DIR/$NEW_SCHEME_NAME"
fi
print_success "Dev用Schemeの設定を修正しました"

# ==================================================================

# Stg用のSchemeファイルを作成
STG_SCHEME_NAME="${PROJECT_NAME}-Stg.xcscheme"
print_info "Stg用Schemeを処理中: $STG_SCHEME_NAME"

# 既存ファイルがない場合のみコピー
if [ ! -f "$SCHEMES_DIR/$STG_SCHEME_NAME" ]; then
    cp "$SCHEMES_DIR/$NEW_SCHEME_NAME" "$SCHEMES_DIR/$STG_SCHEME_NAME"
    print_info "Stg用Schemeを新規作成しました"
else
    print_info "既存のStg用Schemeを更新します"
fi
# Stg用の設定に変更
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS (BSD sed)
    # Test, Run, Analyze: Debug-Dev/Debug-Stg/Debug-Prod → Debug-Stg
    sed -i '' '/<TestAction/,/<\/TestAction>/s/Debug-[A-Za-z]*/Debug-Stg/g' "$SCHEMES_DIR/$STG_SCHEME_NAME"
    sed -i '' '/<LaunchAction/,/<\/LaunchAction>/s/Debug-[A-Za-z]*/Debug-Stg/g' "$SCHEMES_DIR/$STG_SCHEME_NAME"
    sed -i '' '/<AnalyzeAction/,/<\/AnalyzeAction>/s/Debug-[A-Za-z]*/Debug-Stg/g' "$SCHEMES_DIR/$STG_SCHEME_NAME"
    # Profile, Archive: Release-Dev/Release-Stg/Release-Prod → Release-Stg
    sed -i '' '/<ProfileAction/,/<\/ProfileAction>/s/Release-[A-Za-z]*/Release-Stg/g' "$SCHEMES_DIR/$STG_SCHEME_NAME"
    sed -i '' '/<ArchiveAction/,/<\/ArchiveAction>/s/Release-[A-Za-z]*/Release-Stg/g' "$SCHEMES_DIR/$STG_SCHEME_NAME"
else
    # Linux (GNU sed)
    sed -i '/<TestAction/,/<\/TestAction>/s/Debug-[A-Za-z]*/Debug-Stg/g' "$SCHEMES_DIR/$STG_SCHEME_NAME"
    sed -i '/<LaunchAction/,/<\/LaunchAction>/s/Debug-[A-Za-z]*/Debug-Stg/g' "$SCHEMES_DIR/$STG_SCHEME_NAME"
    sed -i '/<AnalyzeAction/,/<\/AnalyzeAction>/s/Debug-[A-Za-z]*/Debug-Stg/g' "$SCHEMES_DIR/$STG_SCHEME_NAME"
    sed -i '/<ProfileAction/,/<\/ProfileAction>/s/Release-[A-Za-z]*/Release-Stg/g' "$SCHEMES_DIR/$STG_SCHEME_NAME"
    sed -i '/<ArchiveAction/,/<\/ArchiveAction>/s/Release-[A-Za-z]*/Release-Stg/g' "$SCHEMES_DIR/$STG_SCHEME_NAME"
fi
print_success "Stg用Schemeを処理しました: $STG_SCHEME_NAME"

# ==================================================================

# Prod用のSchemeファイルを作成
PROD_SCHEME_NAME="${PROJECT_NAME}-Prod.xcscheme"
print_info "Prod用Schemeを処理中: $PROD_SCHEME_NAME"

# 既存ファイルがない場合のみコピー
if [ ! -f "$SCHEMES_DIR/$PROD_SCHEME_NAME" ]; then
    cp "$SCHEMES_DIR/$NEW_SCHEME_NAME" "$SCHEMES_DIR/$PROD_SCHEME_NAME"
    print_info "Prod用Schemeを新規作成しました"
else
    print_info "既存のProd用Schemeを更新します"
fi
# Prod用の設定に変更
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS (BSD sed)
    # Test, Run, Analyze: Debug-Dev/Debug-Stg/Debug-Prod → Debug-Prod
    sed -i '' '/<TestAction/,/<\/TestAction>/s/Debug-[A-Za-z]*/Debug-Prod/g' "$SCHEMES_DIR/$PROD_SCHEME_NAME"
    sed -i '' '/<LaunchAction/,/<\/LaunchAction>/s/Debug-[A-Za-z]*/Debug-Prod/g' "$SCHEMES_DIR/$PROD_SCHEME_NAME"
    sed -i '' '/<AnalyzeAction/,/<\/AnalyzeAction>/s/Debug-[A-Za-z]*/Debug-Prod/g' "$SCHEMES_DIR/$PROD_SCHEME_NAME"
    # Profile, Archive: Release-Dev/Release-Stg/Release-Prod → Release-Prod
    sed -i '' '/<ProfileAction/,/<\/ProfileAction>/s/Release-[A-Za-z]*/Release-Prod/g' "$SCHEMES_DIR/$PROD_SCHEME_NAME"
    sed -i '' '/<ArchiveAction/,/<\/ArchiveAction>/s/Release-[A-Za-z]*/Release-Prod/g' "$SCHEMES_DIR/$PROD_SCHEME_NAME"
else
    # Linux (GNU sed)
    sed -i '/<TestAction/,/<\/TestAction>/s/Debug-[A-Za-z]*/Debug-Prod/g' "$SCHEMES_DIR/$PROD_SCHEME_NAME"
    sed -i '/<LaunchAction/,/<\/LaunchAction>/s/Debug-[A-Za-z]*/Debug-Prod/g' "$SCHEMES_DIR/$PROD_SCHEME_NAME"
    sed -i '/<AnalyzeAction/,/<\/AnalyzeAction>/s/Debug-[A-Za-z]*/Debug-Prod/g' "$SCHEMES_DIR/$PROD_SCHEME_NAME"
    sed -i '/<ProfileAction/,/<\/ProfileAction>/s/Release-[A-Za-z]*/Release-Prod/g' "$SCHEMES_DIR/$PROD_SCHEME_NAME"
    sed -i '/<ArchiveAction/,/<\/ArchiveAction>/s/Release-[A-Za-z]*/Release-Prod/g' "$SCHEMES_DIR/$PROD_SCHEME_NAME"
fi
print_success "Prod用Schemeを処理しました: $PROD_SCHEME_NAME"

# ==================================================================

# Git の状態を確認
if [ -d ".git" ]; then
    print_info "Git リポジトリでの変更状況:"
    git status --porcelain | grep -E "(xcscheme|\.xcodeproj)" || echo "  Xcodeプロジェクト関連の変更はありません"
fi

print_success "全てのSchemeファイルの作成が完了しました！"
print_info "作成されたScheme:"
print_info "  - $NEW_SCHEME_NAME (Dev用)"
print_info "  - $STG_SCHEME_NAME (Stg用)"
print_info "  - $PROD_SCHEME_NAME (Prod用)"
print_info "注意: Xcodeを再起動して変更を反映させてください"
