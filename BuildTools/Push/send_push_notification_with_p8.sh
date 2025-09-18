#!/bin/sh

# ------ 個別設定項目
bundleId=jp.co.xxxxxxx.xxxxxxxxxxxxx    # アプリのバンドルID
deviceToken=xxxxx                       # デバイストークン
authKey="./xxxxx.p8"                    # APNs 認証キーのファイルを指定
authKeyId=xxxxx                         # キー ID
teamId=xxxxxxxx                         # チーム ID
# ------ 個別設定項目終了

## distribution
endpoint=https://api.push.apple.com

## development
# endpoint=https://api.development.push.apple.com

read -r -d '' payload <<-'EOF'
 {
    "aps": {
       "badge": 1,
       "category": "カテゴリー",
       "alert": {
          "title": "PUSHテスト",
          "subtitle": "PUSHテストサブタイトル",
          "body": "PUSHテストボディ"
       },
       "mutable-content": 1
    },
    "custom": {
       "url": "https://xxxxxxxxxx"
    }
 }
EOF

base64() {
   openssl base64 -e -A | tr -- '+/' '-_' | tr -d =
}

sign() {
   printf "$1"| openssl dgst -binary -sha256 -sign "$authKey" | base64
}

time=$(date +%s)
header=$(printf '{ "alg": "ES256", "kid": "%s" }' "$authKeyId" | base64)
claims=$(printf '{ "iss": "%s", "iat": %d }' "$teamId" "$time" | base64)
jwt="$header.$claims.$(sign $header.$claims)"

curl --verbose \
   --header "content-type: application/json" \
   --header "authorization: bearer $jwt" \
   --header "apns-topic: $bundleId" \
   --data "$payload" \
   $endpoint/3/device/$deviceToken
   