#!/bin/bash

# 入出力ファイルパス
INPUT_FILE="./Package/Sources/Resources/ja.lproj/Localizable.strings"
OUTPUT_FILE="./Package/Sources/Resources/R.swift"

# 入力ファイルの存在確認
if [[ ! -f "$INPUT_FILE" ]]; then
    echo "エラー: $INPUT_FILE が見つかりません"
    exit 1
fi

# 出力ファイルにヘッダーを書き込み
cat <<EOF > "$OUTPUT_FILE"
import Foundation

// swiftlint:disable type_body_length file_length identifier_name

public enum R { // swiftlint:disable:this type_name
EOF

# Localizableファイルを1行ずつ処理
grep -E '^"[^"]+"' "$INPUT_FILE" | while read -r line; do
    # キーと値を取得
    key=$(printf '%s' "$line" | sed -nE 's/^"([^"]*)"[[:space:]]*=[[:space:]]*".*$/\1/p')
    # 改行を含む値を適切に処理
    value=$(printf '%s' "$line" | sed -nE 's/^"[^"]*"[[:space:]]*=[[:space:]]*"([^"]*(\\"[^"]*)*)"[[:space:]]*;.*$/\1/p')

    # キーが空ならスキップ
    if [[ -z "$key" ]]; then
        continue
    fi

    # 行末以外の改行をスペースに変換し、行末の空白は削除
    value_for_comment=$(echo "$value" | tr '\n' ' ' | sed 's/[[:space:]]*$//')

    # キーをキャメルケースに変換
    swift_key=$(echo "$key" | awk -F'_' '{ 
        for(i=1; i<=NF; i++) {
            if (i == 1) {
                $i=tolower(substr($i,1,1)) substr($i,2)
            } else {
                $i=toupper(substr($i,1,1)) substr($i,2)
            }
        }
    } 1' OFS='')

    # フォーマット指定子をチェック
    if [[ "$value" =~ (%[@d]) ]]; then
        # フォーマット指定子の数をカウント
        format_count=$(echo "$value" | grep -o '%[@d]' | wc -l)

        # 引数の型を決定
        args=""
        args_values=""
        for i in $(seq 1 $format_count); do
            if [[ $i -gt 1 ]]; then
                args="${args}, "
                args_values="${args_values}, "
            fi

            # i番目のフォーマット指定子を取得して型を判定
            format_type=$(echo "$value" | grep -o '%[@d]' | sed -n "${i}p")
            if [[ "$format_type" == "%d" ]]; then
                args="${args}_ v${i}: Int"
                args_values="${args_values}v${i}"
            else
                args="${args}_ v${i}: String"
                args_values="${args_values}v${i}"
            fi
        done

        # フォーマット文字列を使用するメソッドを生成
        echo "    // 文言： $value_for_comment" >> "$OUTPUT_FILE"
        echo "    public static let $swift_key = { ($args) -> String in" >> "$OUTPUT_FILE"
        echo "        String(format: \"$key\".localized, $args_values)" >> "$OUTPUT_FILE"
        echo "    }\n" >> "$OUTPUT_FILE"
    else
        # 通常の文字列の場合
        echo "    // 文言： $value_for_comment" >> "$OUTPUT_FILE"
        echo "    public static let $swift_key = \"$key\".localized" >> "$OUTPUT_FILE"
    fi

done

# フッター
cat <<EOF >> "$OUTPUT_FILE"
}

// swiftlint:enable type_body_length file_length identifier_name
EOF

echo "$OUTPUT_FILE を生成しました"
