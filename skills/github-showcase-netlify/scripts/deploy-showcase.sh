#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-$(pwd)}"
PUBLISH_DIR="${PUBLISH_DIR:-dist}"
BUILD_COMMAND="${BUILD_COMMAND:-npm run build}"
SITE_NAME="${NETLIFY_SITE_NAME:-}"

cd "$ROOT"

if [[ ! -f package.json ]]; then
  echo "错误：在项目目录中没有找到 package.json：$ROOT" >&2
  exit 1
fi

if [[ -z "$SITE_NAME" ]]; then
  SITE_NAME="$(node -e "const fs=require('fs'); const p=JSON.parse(fs.readFileSync('package.json','utf8')); console.log((p.name || require('path').basename(process.cwd())).replace(/[^a-zA-Z0-9-]/g,'-').toLowerCase())")"
fi

if [[ ! -f netlify.toml ]]; then
  cat > netlify.toml <<TOML
[build]
  command = "$BUILD_COMMAND"
  publish = "$PUBLISH_DIR"
TOML
  echo "已创建 netlify.toml。"
fi

echo "正在检查 Netlify 登录状态..."
STATUS_FILE="$(mktemp)"
trap 'rm -f "$STATUS_FILE"' EXIT
if ! npx netlify status >"$STATUS_FILE" 2>&1; then
  if grep -qi "not logged" "$STATUS_FILE"; then
    cat "$STATUS_FILE"
    echo "错误：Netlify CLI 还没有登录。请先运行：npx netlify login" >&2
    exit 2
  fi
fi
cat "$STATUS_FILE"

if [[ ! -d node_modules ]]; then
  echo "正在安装依赖..."
  npm install
fi

echo "如果项目存在 sync:data 脚本，则刷新项目数据..."
npm run sync:data --if-present

echo "正在构建网站..."
eval "$BUILD_COMMAND"

if [[ ! -d "$PUBLISH_DIR" ]]; then
  echo "错误：没有找到发布目录：$PUBLISH_DIR" >&2
  exit 3
fi

echo "正在发布到 Netlify 生产站点：$SITE_NAME"
DEPLOY_OUTPUT="$(npx netlify deploy --prod --site-name "$SITE_NAME" --dir "$PUBLISH_DIR" --no-build --message "Production deploy from github-showcase-netlify skill")"
echo "$DEPLOY_OUTPUT"

PROD_URL="$(printf '%s\n' "$DEPLOY_OUTPUT" | sed -nE 's/^Production URL:[[:space:]]*<?([^>[:space:]]+)>?.*/\1/p' | tail -1)"
if [[ -n "$PROD_URL" ]]; then
  echo "正在验证线上地址：$PROD_URL"
  curl -I "$PROD_URL"
else
  echo "警告：没有从 Netlify 输出中解析到生产地址，请手动查看上面的发布结果。" >&2
fi
