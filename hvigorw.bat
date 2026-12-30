@echo off
cd /d "%~dp0"

if not exist "node_modules\@ohos\hvigor\bin\hvigor.js" (
  echo Please run "npm ci" first.
  exit /b 1
)

node "node_modules\@ohos\hvigor\bin\hvigor.js" %*

