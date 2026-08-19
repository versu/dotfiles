#!/bin/bash
set -eu

source "$(dirname "$0")/common.sh"

# ------------------------------------------------------------------------------------------------------------------
# Playwright 用ブラウザ(Google Chrome)のインストール
# ※補足
# Playwright CLI 自体は mise 管理(config/mise/config.toml)だが、Chrome の導入は apt 経由で sudo が必要なため
# mise の postinstall では完結しない(非対話環境ではパスワード入力できず失敗する)ので、ここに分離している
# ------------------------------------------------------------------------------------------------------------------
echo_info "Playwright 用 Google Chromeのインストール確認"
if type google-chrome &>/dev/null; then
  echo_skip "Google Chromeは既にインストールされています（スキップ）"
else
  echo_info "Google Chromeをインストールします..."
  mise exec npm:playwright -- playwright install chrome
  echo_success "Google Chromeのインストールが完了しました"
fi
