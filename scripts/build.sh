#!/usr/bin/env bash
# 本地构建 HAP。先 export OHOS_BASE_SDK_HOME 指向含 12/ets 的 SDK 目录。
set -euo pipefail

cd "$(dirname "$0")/.."

if [ -z "${OHOS_BASE_SDK_HOME:-}" ]; then
  echo "请先设置 OHOS_BASE_SDK_HOME，例如：export OHOS_BASE_SDK_HOME=\$HOME/ohos-sdk-layout" >&2
  exit 1
fi

export DEVECO_SDK_HOME="${DEVECO_SDK_HOME:-$OHOS_BASE_SDK_HOME}"

if [ ! -d node_modules/@ohos/hvigor ]; then
  npm ci
fi

node node_modules/@ohos/hvigor/bin/hvigor.js --mode module \
  -p product=default -p "buildMode=${BUILD_MODE:-release}" assembleHap --no-daemon

echo "HAP 输出：entry/build/default/outputs/default/"

