#!/usr/bin/env bash
# 把 FongMi/TV 换成自己的壳：改包名 + 应用名
# 用法：在源码根目录执行（CI 里已 cd 到仓库根）
set -euo pipefail

OLD_ID="com.fongmi.android.tv"
NEW_ID="com.ml1212.tv"
APP_NAME="魔力电视"

echo "== 1. 改 applicationId（安装身份）=="
if grep -q "$OLD_ID" app/build.gradle; then
  sed -i "s/applicationId \"${OLD_ID}\"/applicationId \"${NEW_ID}\"/" app/build.gradle
  echo "   app/build.gradle: ${OLD_ID} -> ${NEW_ID}"
else
  echo "   ! 没在 app/build.gradle 找到 applicationId，跳过"
fi

echo "== 2. 改应用名 =="
changed=0
while IFS= read -r f; do
  if grep -q '<string name="app_name"' "$f"; then
    sed -i "s|<string name=\"app_name\">[^<]*</string>|<string name=\"app_name\">${APP_NAME}</string>|" "$f"
    echo "   $f"
    changed=1
  fi
done < <(find app/src -name "strings.xml" -path "*values*" ! -path "*values-*")
[ "$changed" = 0 ] && echo "   ! 没找到 app_name，跳过"

echo "== 3. 清理构建缓存 =="
rm -rf app/build .gradle 2>/dev/null || true

echo "完成：${APP_NAME}（applicationId=${NEW_ID}）"
echo "提示：默认接口地址在首次启动时填写，或用 https://tv.ml1212.cc/config.json"
